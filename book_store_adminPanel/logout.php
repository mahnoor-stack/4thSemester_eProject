<?php

session_start(); //This line starts the session or resumes existing session
session_unset(); //Clears all session variables, removes values inside $_SESSION array
session_destroy();
// Fully ends the session
//  Removes the session from server
//  Even session ID is invalidated
//  User has to login again to create new session
header("Location: login.php");
exit();