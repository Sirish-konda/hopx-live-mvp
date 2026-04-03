<?php
require_once '../config/cors.php';
require_once '../config/db.php';
require_once '../utils/response.php';

$sql = "SELECT p.*, c.name AS category_name
        FROM providers p
        JOIN service_categories c ON p.category_id = c.id
        ORDER BY p.id DESC";

$stmt = $pdo->query($sql);
$providers = $stmt->fetchAll(PDO::FETCH_ASSOC);

sendResponse(true, "Providers fetched successfully", $providers);
?>