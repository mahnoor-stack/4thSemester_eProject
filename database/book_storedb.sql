-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 26, 2026 at 09:37 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `book_storedb`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin_login`
--

CREATE TABLE `admin_login` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_login`
--

INSERT INTO `admin_login` (`id`, `name`, `email`, `password`) VALUES
(1, 'Mahnoor', 'admin@bookstore.com', '$2y$10$oUWNucREXnEkRUGeayYIe.oNdzLN40Zg7DVJTZ9f7nabBDUqkCcAq');

-- --------------------------------------------------------

--
-- Table structure for table `booksdata`
--

CREATE TABLE `booksdata` (
  `book_id` int(11) NOT NULL,
  `book_title` varchar(255) NOT NULL,
  `author` varchar(150) NOT NULL,
  `genre` varchar(100) NOT NULL,
  `category` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `stock` int(11) DEFAULT 0,
  `cover_image` varchar(255) DEFAULT NULL,
  `pages` int(11) DEFAULT NULL,
  `display_tag` enum('Standard','Bestseller','New Arrival') DEFAULT 'Standard',
  `status` enum('Available','Out of Stock','Hidden') DEFAULT 'Available',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `category_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `booksdata`
--

INSERT INTO `booksdata` (`book_id`, `book_title`, `author`, `genre`, `category`, `description`, `price`, `stock`, `cover_image`, `pages`, `display_tag`, `status`, `created_at`, `category_id`) VALUES
(1, 'Harry Potter', 'J. K. Rowling', 'Fantasy', 'Fiction', 'In Harry Potter and the Chamber of Secrets, Harry’s second year at Hogwarts is threatened by a dark legacy. Warned by a house-elf to stay away, Harry returns to find students being Petrified by an unseen monster. He and his friends must uncover the school’s history to defeat the Heir of Slytherin', 3000.00, 16, 'uploads/books/book_1784270931_6a59d053ab684.jpeg', 345, 'Bestseller', 'Available', '2026-07-17 06:48:40', 3),
(2, 'Code: The Hidden Language of Computer Hardware and Software', 'Charles Petzold', 'Nonfiction', 'Technology', 'Charles PetzCode: The Hidden Language of Computer Hardware and Software by Charles Petzold is a brilliant, highly accessible journey through the secret inner workings of computers. Using everyday objects and familiar systems like Morse code, flashlights, and Braille, it builds a foundation from simple electric circuits and logic gates up to modern Central Processing Units (CPUs) and operating systemsold', 1357.00, 24, 'uploads/books/book_1784271877_6a59d405da96c.png', 400, 'Standard', 'Available', '2026-07-17 07:04:21', 1),
(3, 'The Kite Runner', 'Khaled Hosseini', 'Historical Fiction', 'Fiction', 'The Kite Runner by Khaled Hosseini is a powerful, emotional story of friendship, betrayal, and redemption. Set against the turbulent backdrop of Afghanistan\'s history—from its final monarchy to the Soviet invasion and Taliban rule—it follows Amir, a privileged boy from Kabul, and his lifelong quest to atone for a cowardly act against his loyal servant and childhood friend, Hassan.', 599.00, 40, 'uploads/books/book_1784273164_6a59d90c1dc17.jpeg', 345, 'New Arrival', 'Available', '2026-07-17 07:26:04', 3),
(5, 'The Name of the Wind', 'Patrick Rothfuss', 'Fantasy', 'Fiction', 'The Name of the Wind by Patrick Rothfuss is an epic fantasy novel about Kvothe, a notorious wizard, musician, and adventurer. The story is told in his own voice as he recounts his journey from a traveling troupe, to a feral orphan, and finally to a legendary hero.', 1200.00, 4, 'uploads/books/book_1784273668_6a59db0447b4a.jpeg', 736, 'Bestseller', 'Available', '2026-07-17 07:34:28', 3),
(6, 'Salt, Fat, Acid, Heat: Mastering the Elements of Good Cooking', 'Samin Nosrat', 'Nonfiction', 'Cooking', 'Salt, Fat, Acid, Heat by Samin Nosrat is a visionary, James Beard Award-winning guide that teaches you how to cook without strict recipes. By mastering four fundamental elements—Salt (enhances flavor), Fat (delivers flavor/texture), Acid (balances flavors), and Heat (controls texture)—you can confidently craft delicious meals with any ingredients.', 9995.00, 29, 'uploads/books/book_1784273962_6a59dc2a025d6.jpeg', 480, 'New Arrival', 'Available', '2026-07-17 07:39:22', 2),
(7, 'World Travel: An Irreverent Guide', ' Anthony Bourdain', 'Travel', 'Travel', 'World Travel: An Irreverent Guide is a posthumous travel book co-authored by culinary icon Anthony Bourdain and his long-time assistant Laurie Woolever. It pairs Bourdain\'s signature wit with practical destination guides, local food recommendations, and deeply personal storytelling across 43 countries.', 4045.00, 11, 'uploads/books/book_1784274329_6a59dd990caf7.jpeg', 480, 'Standard', 'Available', '2026-07-17 07:45:29', 5),
(8, ' The Haunting of Hill House', 'Shirley Jackson', 'Gothic fiction and psychological horror', 'Fiction', 'The Haunting of Hill House is a famous 1959 Gothic horror novel by Shirley Jackson about four seekers—including a paranormal researcher and a fragile, lonely woman named Eleanor—who stay in a lonely, eerie mansion to study supernatural events, leading to psychological terror', 599.00, 0, 'uploads/books/book_1786320400_6a7916103eb24.jpeg', 288, 'Bestseller', 'Out of Stock', '2026-08-10 00:06:40', 3),
(9, 'The Book Thief', 'Markus Zusak', 'Historical Fiction', 'Fiction', 'The Book Thief by Markus Zusak is a historical novel set in Nazi Germany during World War II, uniquely narrated by a compassionate and reflective persona of Death.', 1480.00, 54, 'uploads/books/book_1788762459_6a9e595bd12ff.jpeg', 608, 'New Arrival', 'Available', '2026-09-07 06:27:39', 3),
(10, 'The Alchemist', 'Paulo Coelho', 'Adventure', 'Fiction', 'The Alchemist by Paulo Coelho (1988) is a philosophical fable about a young Spanish shepherd named Santiago who journeys to Egypt to find hidden treasure after having a recurring dream. Along the way, he learns to read omens, listen to his heart, and pursue his \"Personal Legend\"—his true calling in life.', 1660.00, 71, 'uploads/books/book_1795942595_6b0be8c3a1649.jpeg', 208, 'New Arrival', 'Available', '2026-11-29 08:56:35', 3),
(11, 'Mindset: The New Psychology of Success', 'Carol S. Dweck', 'Psychology & Self-Help', 'Education', 'Mindset: The New Psychology of Success (2006) by psychologist Carol S. Dweck argues that your core beliefs about your abilities shape your resilience, learning, and achievement more than innate talent alone.', 2595.00, 55, 'uploads/books/book_1795943373_6b0bebcd65602.jpeg', 320, 'Bestseller', 'Available', '2026-11-29 09:09:33', 7);

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `icon_name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `category_name`, `icon_name`) VALUES
(1, 'Technology', 'computer'),
(2, 'Cooking', 'restaurant'),
(3, 'Fiction', 'auto_stories'),
(4, 'Horror', 'dark_mode'),
(5, 'Travel', 'flight'),
(6, 'Fantasy', 'auto_awesome'),
(7, 'Education', 'school');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `firebase_uid` varchar(128) NOT NULL,
  `customer_name` varchar(100) NOT NULL,
  `phone` varchar(30) NOT NULL,
  `shipping_address` text NOT NULL,
  `payment_status` enum('Unpaid','Paid') NOT NULL DEFAULT 'Unpaid',
  `total_amount` decimal(10,2) NOT NULL,
  `status` enum('Pending','Processing','Shipped','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `firebase_uid`, `customer_name`, `phone`, `shipping_address`, `payment_status`, `total_amount`, `status`, `created_at`, `updated_at`) VALUES
(1, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', '03457288874', 'Malir City, Karachi', 'Unpaid', 9025.00, 'Pending', '2026-12-24 01:16:02', '2026-12-24 01:16:02'),
(2, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', '0365234533', 'Malir City, Karachi', 'Unpaid', 6000.00, 'Pending', '2026-12-24 06:59:55', '2026-12-24 06:59:55'),
(3, '94FWfVfhe4QwtaeYNxpDeKWkGjD2', 'CKR', '036519962669', 'Gulshan e Iqbal, Karachi.', 'Unpaid', 8090.00, 'Pending', '2026-12-25 04:24:16', '2026-12-25 04:24:16'),
(4, '94FWfVfhe4QwtaeYNxpDeKWkGjD2', 'CKR', '036559862143', 'Gulshan e Iqbal, Karachi.', 'Unpaid', 1480.00, 'Processing', '2026-12-25 04:36:26', '2026-12-25 07:19:42'),
(5, 'Z3pt1nIHBzTUWgqFK63zw5D8b5W2', 'CKR', '08528459842', 'Gulshan e Iqbal, Karachi', 'Unpaid', 3017.00, 'Pending', '2026-12-25 13:00:30', '2026-12-25 13:00:30'),
(6, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', '0985366985', 'Malir City,Karachi', 'Unpaid', 1480.00, 'Cancelled', '2026-12-26 01:53:56', '2026-12-26 01:54:14');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `item_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `book_id` int(11) DEFAULT NULL,
  `book_title` varchar(255) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `quantity` int(11) NOT NULL,
  `cover_image` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`item_id`, `order_id`, `book_id`, `book_title`, `price`, `quantity`, `cover_image`) VALUES
(1, 1, 10, 'The Alchemist', 1660.00, 3, 'uploads/books/book_1795942595_6b0be8c3a1649.jpeg'),
(2, 1, 7, 'World Travel: An Irreverent Guide', 4045.00, 1, 'uploads/books/book_1784274329_6a59dd990caf7.jpeg'),
(3, 2, 1, 'Harry Potter', 3000.00, 2, 'uploads/books/book_1784270931_6a59d053ab684.jpeg'),
(4, 3, 7, 'World Travel: An Irreverent Guide', 4045.00, 2, 'uploads/books/book_1784274329_6a59dd990caf7.jpeg'),
(5, 4, 9, 'The Book Thief', 1480.00, 1, 'uploads/books/book_1788762459_6a9e595bd12ff.jpeg'),
(6, 5, 10, 'The Alchemist', 1660.00, 1, 'uploads/books/book_1795942595_6b0be8c3a1649.jpeg'),
(7, 5, 2, 'Code: The Hidden Language of Computer Hardware and Software', 1357.00, 1, 'uploads/books/book_1784271877_6a59d405da96c.png'),
(8, 6, 9, 'The Book Thief', 1480.00, 1, 'uploads/books/book_1788762459_6a9e595bd12ff.jpeg');

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `review_id` int(11) NOT NULL,
  `book_id` int(11) NOT NULL,
  `firebase_uid` varchar(128) NOT NULL,
  `user_name` varchar(100) NOT NULL,
  `rating` tinyint(4) NOT NULL,
  `comment` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`review_id`, `book_id`, `firebase_uid`, `user_name`, `rating`, `comment`, `created_at`) VALUES
(1, 1, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', 4, 'Amazing book! i have read it 5 times.', '2026-12-25 00:32:45'),
(4, 5, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', 3, 'Good Storyline! Recommended 👍🏻', '2026-12-25 04:16:58'),
(5, 10, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', 3, 'Good Storyline! Recommended.', '2026-12-26 01:55:20');

-- --------------------------------------------------------

--
-- Table structure for table `review_likes`
--

CREATE TABLE `review_likes` (
  `like_id` int(11) NOT NULL,
  `review_id` int(11) NOT NULL,
  `firebase_uid` varchar(128) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `review_likes`
--

INSERT INTO `review_likes` (`like_id`, `review_id`, `firebase_uid`) VALUES
(2, 1, '0VrfULQx7KeXrbzA74UpRd11LjH3'),
(4, 1, '94FWfVfhe4QwtaeYNxpDeKWkGjD2'),
(3, 4, '0VrfULQx7KeXrbzA74UpRd11LjH3'),
(6, 5, '0VrfULQx7KeXrbzA74UpRd11LjH3');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `firebase_uid` varchar(128) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `address` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `firebase_uid`, `name`, `email`, `address`, `created_at`) VALUES
(1, '0VrfULQx7KeXrbzA74UpRd11LjH3', 'Mahnoor Asif', 'mahnoorasif626@gmail.com', NULL, '2026-12-25 08:54:21'),
(2, 'Z3pt1nIHBzTUWgqFK63zw5D8b5W2', 'CKR', 'mahnoorasif268@gmail.com', 'Gulshan e Iqbal, Karachi', '2026-12-25 08:55:54'),
(6, 'plFIXK4JTLPZemQGsLerm7ihrsb2', 'Mina Asif', 'shahmina814@gmail.com', NULL, '2026-12-25 13:47:31');

-- --------------------------------------------------------

--
-- Table structure for table `wishlist`
--

CREATE TABLE `wishlist` (
  `wishlist_id` int(11) NOT NULL,
  `firebase_uid` varchar(128) NOT NULL,
  `book_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `wishlist`
--

INSERT INTO `wishlist` (`wishlist_id`, `firebase_uid`, `book_id`, `created_at`) VALUES
(7, '94FWfVfhe4QwtaeYNxpDeKWkGjD2', 9, '2026-12-25 04:21:45'),
(8, '94FWfVfhe4QwtaeYNxpDeKWkGjD2', 10, '2026-12-25 04:22:14'),
(9, 'Z3pt1nIHBzTUWgqFK63zw5D8b5W2', 10, '2026-12-25 12:59:34'),
(10, 'Z3pt1nIHBzTUWgqFK63zw5D8b5W2', 3, '2026-12-25 12:59:49'),
(19, 'plFIXK4JTLPZemQGsLerm7ihrsb2', 9, '2026-12-25 14:40:54'),
(20, '0VrfULQx7KeXrbzA74UpRd11LjH3', 10, '2026-12-26 01:52:42');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin_login`
--
ALTER TABLE `admin_login`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `booksdata`
--
ALTER TABLE `booksdata`
  ADD PRIMARY KEY (`book_id`),
  ADD KEY `fk_booksdata_category` (`category_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `category_name` (`category_name`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `idx_orders_uid` (`firebase_uid`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`item_id`),
  ADD KEY `fk_items_order` (`order_id`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD UNIQUE KEY `uq_review` (`book_id`,`firebase_uid`);

--
-- Indexes for table `review_likes`
--
ALTER TABLE `review_likes`
  ADD PRIMARY KEY (`like_id`),
  ADD UNIQUE KEY `uq_like` (`review_id`,`firebase_uid`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `firebase_uid` (`firebase_uid`);

--
-- Indexes for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD PRIMARY KEY (`wishlist_id`),
  ADD UNIQUE KEY `uq_wishlist` (`firebase_uid`,`book_id`),
  ADD KEY `fk_wishlist_book` (`book_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin_login`
--
ALTER TABLE `admin_login`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `booksdata`
--
ALTER TABLE `booksdata`
  MODIFY `book_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `review_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `review_likes`
--
ALTER TABLE `review_likes`
  MODIFY `like_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `wishlist`
--
ALTER TABLE `wishlist`
  MODIFY `wishlist_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `booksdata`
--
ALTER TABLE `booksdata`
  ADD CONSTRAINT `fk_booksdata_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON UPDATE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `fk_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_reviews_book` FOREIGN KEY (`book_id`) REFERENCES `booksdata` (`book_id`) ON DELETE CASCADE;

--
-- Constraints for table `review_likes`
--
ALTER TABLE `review_likes`
  ADD CONSTRAINT `fk_likes_review` FOREIGN KEY (`review_id`) REFERENCES `reviews` (`review_id`) ON DELETE CASCADE;

--
-- Constraints for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD CONSTRAINT `fk_wishlist_book` FOREIGN KEY (`book_id`) REFERENCES `booksdata` (`book_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
