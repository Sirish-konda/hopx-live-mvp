<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';
require_once '../utils/auth.php';

$data = json_decode(file_get_contents("php://input"), true);

$name = trim($data['name'] ?? '');
$email = trim($data['email'] ?? '');
$password = trim($data['password'] ?? '');

if (!$name || !$email || !$password) {
    sendResponse(false, "All fields are required", null, 400);
}

$stmt = $pdo->prepare("SELECT id FROM users WHERE email = ?");
$stmt->execute([$email]);

if ($stmt->fetch()) {
    sendResponse(false, "Email already exists", null, 409);
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);
$token = generateToken();

$stmt = $pdo->prepare("INSERT INTO users (name, email, password_hash, token) VALUES (?, ?, ?, ?)");
$stmt->execute([$name, $email, $passwordHash, $token]);

sendResponse(true, "User registered successfully", [
    "token" => $token,
    "name" => $name,
    "email" => $email
]);
?>