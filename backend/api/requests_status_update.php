<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$data = json_decode(file_get_contents("php://input"), true);

$id = $data['id'] ?? null;
$status = $data['status'] ?? null;

$allowed = ['open', 'in_progress', 'fulfilled', 'cancelled'];

if (!$id || !$status) {
    sendResponse(false, "ID and status are required", null, 400);
}

if (!in_array($status, $allowed)) {
    sendResponse(false, "Invalid status", null, 400);
}

$stmt = $pdo->prepare("UPDATE service_requests SET status = ? WHERE id = ?");
$stmt->execute([$status, $id]);

sendResponse(true, "Request status updated successfully");
?>