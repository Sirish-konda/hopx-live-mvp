<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$sql = "SELECT sr.*, c.name AS category_name
        FROM service_requests sr
        JOIN service_categories c ON sr.category_id = c.id
        ORDER BY sr.id DESC";

$stmt = $pdo->query($sql);
$requests = $stmt->fetchAll(PDO::FETCH_ASSOC);

sendResponse(true, "Requests fetched successfully", $requests);
?>