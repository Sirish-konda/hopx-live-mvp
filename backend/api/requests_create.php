<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$data = json_decode(file_get_contents("php://input"), true);

$user_id = $data['user_id'] ?? null;
$category_id = $data['category_id'] ?? null;
$subcategory = $data['subcategory'] ?? '';
$role_service_type = $data['role_service_type'] ?? '';
$quantity_needed = $data['quantity_needed'] ?? 1;
$start_date = $data['start_date'] ?? '';
$end_date = $data['end_date'] ?? '';
$shift_timing = $data['shift_timing'] ?? '';
$duration = $data['duration'] ?? '';
$work_mode = $data['work_mode'] ?? 'on_site';
$location = $data['location'] ?? '';
$budget_type = $data['budget_type'] ?? 'fixed';
$budget_amount = $data['budget_amount'] ?? null;
$provider_preference = $data['provider_preference'] ?? 'any';
$tools_required = $data['tools_required'] ?? '';
$transport_requirement = $data['transport_requirement'] ?? '';
$notes = $data['notes'] ?? '';
$partial_fulfillment = $data['partial_fulfillment'] ?? 0;
$order_model = $data['order_model'] ?? 'quantity_booking';

if (!$user_id || !$category_id || !$role_service_type || !$start_date || !$end_date || !$location) {
    sendResponse(false, "Missing required fields", null, 400);
}

$stmt = $pdo->prepare("
    INSERT INTO service_requests (
        user_id, category_id, subcategory, role_service_type, quantity_needed,
        start_date, end_date, shift_timing, duration, work_mode, location,
        budget_type, budget_amount, provider_preference, tools_required,
        transport_requirement, notes, partial_fulfillment, order_model
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
");

$stmt->execute([
    $user_id,
    $category_id,
    $subcategory,
    $role_service_type,
    $quantity_needed,
    $start_date,
    $end_date,
    $shift_timing,
    $duration,
    $work_mode,
    $location,
    $budget_type,
    $budget_amount,
    $provider_preference,
    $tools_required,
    $transport_requirement,
    $notes,
    $partial_fulfillment,
    $order_model
]);

sendResponse(true, "Service request created successfully", [
    "request_id" => $pdo->lastInsertId()
]);
?>