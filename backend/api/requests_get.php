<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$id = $_GET['id'] ?? null;

if (!$id) {
    sendResponse(false, "Request ID is required", null, 400);
}

$sql = "SELECT sr.*, c.name AS category_name
        FROM service_requests sr
        JOIN service_categories c ON sr.category_id = c.id
        WHERE sr.id = ?";

$stmt = $pdo->prepare($sql);
$stmt->execute([$id]);
$request = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$request) {
    sendResponse(false, "Request not found", null, 404);
}

sendResponse(true, "Request fetched successfully", $request);
?>