<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';
require_once '../utils/auth.php';

$data = json_decode(file_get_contents("php://input"), true);

$email = trim($data['email'] ?? '');
$password = trim($data['password'] ?? '');

if (!$email || !$password) {
    sendResponse(false, "Email and password are required", null, 400);
}

$stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
$stmt->execute([$email]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user || !password_verify($password, $user['password_hash'])) {
    sendResponse(false, "Invalid credentials", null, 401);
}

$token = generateToken();
$updateStmt = $pdo->prepare("UPDATE users SET token = ? WHERE id = ?");
$updateStmt->execute([$token, $user['id']]);

sendResponse(true, "Login successful", [
    "token" => $token,
    "user" => [
        "id" => $user['id'],
        "name" => $user['name'],
        "email" => $user['email']
    ]
]);
?>