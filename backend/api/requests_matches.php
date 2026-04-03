<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$request_id = $_GET['request_id'] ?? null;

if (!$request_id) {
    sendResponse(false, "request_id is required", null, 400);
}

$requestStmt = $pdo->prepare("SELECT * FROM service_requests WHERE id = ?");
$requestStmt->execute([$request_id]);
$request = $requestStmt->fetch(PDO::FETCH_ASSOC);

if (!$request) {
    sendResponse(false, "Request not found", null, 404);
}

$sql = "SELECT p.*, c.name AS category_name
        FROM providers p
        JOIN service_categories c ON p.category_id = c.id
        WHERE p.category_id = ?";
$stmt = $pdo->prepare($sql);
$stmt->execute([$request['category_id']]);
$providers = $stmt->fetchAll(PDO::FETCH_ASSOC);

$matches = [];

foreach ($providers as $provider) {
    $score = 0;

    if ($provider['category_id'] == $request['category_id']) {
        $score += 40;
    }

    if (stripos($provider['location'], $request['location']) !== false || stripos($request['location'], $provider['location']) !== false) {
        $score += 25;
    }

    if ((int) $provider['capacity'] >= (int) $request['quantity_needed']) {
        $score += 20;
    }

    if ($request['provider_preference'] === 'any' || $provider['provider_type'] === $request['provider_preference']) {
        $score += 15;
    }

    $provider['match_score'] = $score;
    $matches[] = $provider;
}

usort($matches, function ($a, $b) {
    return $b['match_score'] <=> $a['match_score'];
});

sendResponse(true, "Matched providers fetched successfully", $matches);
?>