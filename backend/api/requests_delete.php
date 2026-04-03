<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

if (!function_exists('sendResponse')) {
    function sendResponse(bool $success, string $message, $data = null, int $status = 200)
    {
        http_response_code($status);
        header('Content-Type: application/json');
        echo json_encode([
            'success' => $success,
            'message' => $message,
            'data' => $data,
        ]);
        exit;
    }
}

$data = json_decode(file_get_contents("php://input"), true);

$id = $data['id'] ?? null;

if (!$id) {
    sendResponse(false, "Request ID is required", null, 400);
}

$stmt = $pdo->prepare("SELECT status FROM service_requests WHERE id = ?");
$stmt->execute([$id]);
$request = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$request) {
    sendResponse(false, "Request not found", null, 404);
}

if (!in_array($request['status'], ['fulfilled', 'cancelled'])) {
    sendResponse(false, "Only closed requests can be deleted", null, 400);
}

$deleteMatchesStmt = $pdo->prepare("DELETE FROM request_matches WHERE request_id = ?");
$deleteMatchesStmt->execute([$id]);

$deleteRequestStmt = $pdo->prepare("DELETE FROM service_requests WHERE id = ?");
$deleteRequestStmt->execute([$id]);

sendResponse(true, "Request deleted successfully");
?>