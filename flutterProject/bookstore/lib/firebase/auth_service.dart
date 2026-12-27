import 'package:bookstore/main.dart';
import 'package:bookstore/screens/home_screen.dart';
import 'package:bookstore/services/api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService {
  //object
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // register
  register(String name, String email, String password) async {
    String cleanEmail = email.trim();

    try {
      // Step 1: Pre-check if email already exists in Firestore
      var existingUserQuery = await _db
          .collection("users")
          .where("email", isEqualTo: cleanEmail)
          .get();

      if (existingUserQuery.docs.isNotEmpty) {
        Get.snackbar(
          "Already Registered",
          "An account with this email already exists. Please log in instead.",
        );
        return;
      }

      // Step 2: Attempt Firebase user creation
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: cleanEmail,
            password: password,
          );

      User? user = userCredential.user;

      if (user != null) {
        // Step 3: Save user information in Firestore
        await _db.collection("users").doc(user.uid).set({
          "id": user.uid,
          "name": name,
          "email": cleanEmail,
          "isverified": false,
        });

        ApiService.post('user_sync.php', {
          'uid': user.uid,
          'name': name,
          'email': cleanEmail,
        });
      }

      await userCredential.user!.sendEmailVerification();
      Get.snackbar("Notification", "Verification mail sent to $cleanEmail.");
    } on FirebaseAuthException catch (e) {
      if (e.code == "email-already-in-use") {
        Get.snackbar(
          "Already Registered",
          "This email is already registered. Please log in instead.",
        );
      } else if (e.code == "invalid-email") {
        Get.snackbar("Invalid Email", "Please enter a valid email address.");
      } else if (e.code == "weak-password") {
        Get.snackbar(
          "Weak Password",
          "Password should be at least 6 characters.",
        );
      } else {
        Get.snackbar("Registration Error", e.message ?? "An error occurred");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  // login
  login(String email, password) async {
    try {
      // 1. Check if user exists in Firestore first
      var userQuery = await _db
          .collection("users")
          .where("email", isEqualTo: email.trim())
          .get();

      if (userQuery.docs.isEmpty) {
        Get.snackbar(
          "User Not Found",
          "User is not registered. Please register first.",
        );
        return;
      }

      // 2. Attempt authentication if email exists
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (userCredential.user!.emailVerified == false) {
        Get.snackbar("Warning", "Verify your email first");
      } else {
        User user = userCredential.user!;

        await _db.collection("users").doc(user.uid).update({
          'isverified': true,
        });
        ApiService.post('user_sync.php', {
          'uid': user.uid,
          'name': userQuery.docs.first.data()['name'] ?? '',
          'email': email.trim(),
        });
        // (userQuery is the Firestore lookup already at the top of login(); it holds
        // the name the user typed at registration.)
        Get.offAll(HomeScreen());
        Get.snackbar("Welcome", "Logged in as $email");
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == "user-not-found") {
        Get.snackbar(
          "User Not Found",
          "User is not registered. Please register first.",
        );
      } else if (e.code == "wrong-password") {
        Get.snackbar("Security Error", "Incorrect password");
      } else if (e.code == "invalid-credential") {
        Get.snackbar(
          "Authentication Error",
          "Invalid email or password. If you don't have an account, please register first.",
        );
      } else {
        Get.snackbar("Error", e.message ?? "An error occurred");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  //logout
  logout() async {
    await _auth.signOut();
    // Reset theme back to default light mode and clear SharedPreferences
    MyApp.resetToLightTheme();
    // Get.offAll(LoginScreen());
  }

  //forget password
  forgotPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      Get.back();
      Get.snackbar(
        "Success",
        "Password reset link sent to $email. Please check your spam.",
      );
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  //change-password
  changePassword(String currentPassword, String newPassword) async {
    try {
      User? currentUser =
          _auth.currentUser; // currently signed-in Firebase user

      if (currentUser != null && currentUser.email != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: currentPassword,
        );

        await currentUser.reauthenticateWithCredential(credential);

        await currentUser.updatePassword(newPassword);
        Get.back();
        Get.snackbar("Success", "Your password has been updated successfully.");
      } else {
        Get.snackbar("Error", "No authenticated user found.");
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == "wrong-password" || e.code == "invalid-credential") {
        Get.snackbar("Security Error", "Incorrect current password");
      } else {
        Get.snackbar("Update Failed", e.message ?? "An error occurred");
      }
    } catch (e) {
      // Catches any other random system errors safely
      Get.snackbar("Error", e.toString());
    }
  }

  // --- UPDATE PROFILE IN FIRESTORE ---
  Future<void> updateUserProfile(String newName, String newAddress) async {
    User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception("No user is currently logged in.");
    }

    // Also update Firebase Auth display name so it stays synced across the app
    await currentUser.updateDisplayName(newName);

    // Update Firestore document safely
    await _db.collection('users').doc(currentUser.uid).set(
      {
        'name': newName,
        'address': newAddress,
        'email': currentUser.email,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    ); // Updates the supplied fields without deleting other existing fields.
    ApiService.post('user_sync.php', {
      'uid': currentUser.uid,
      'name': newName,
      'email': currentUser.email ?? '',
      'address': newAddress,
    });
  }

  // --- UPDATE ADDRESS IN FIRESTORE ---
  Future<void> updateAddress(String newAddress) async {
    User? currentUser = _auth.currentUser;

    if (currentUser == null) return;

    try {
      await _db.collection('users').doc(currentUser.uid).set({
        'address': newAddress,
        'email': currentUser.email,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      ApiService.post('user_sync.php', {
        'uid': currentUser.uid,
        // 'name': newName,
        'email': currentUser.email ?? '',
        'address': newAddress,
      });

      Get.snackbar("Success", "Address updated successfully!");
    } catch (e) {
      Get.snackbar("Error", "Failed to update address: $e");
    }
  }
}
