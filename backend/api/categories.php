<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$stmt = $pdo->query("SELECT * FROM service_categories ORDER BY id ASC");
$categories = $stmt->fetchAll(PDO::FETCH_ASSOC);

sendResponse(true, "Categories fetched successfully", $categories);
?>