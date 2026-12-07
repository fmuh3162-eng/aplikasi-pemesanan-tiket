<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

$host = 'localhost';
$user = 'root';
$pass = '';
$dbname = 'travelhub';

$conn = new mysqli($host, $user, $pass, $dbname);

if ($conn->connect_error) {
    echo json_encode(['error' => 'Koneksi gagal: ' . $conn->connect_error]);
    exit();
}

$result = $conn->query("SELECT * FROM tikets ORDER BY id DESC");

$tikets = [];
while ($row = $result->fetch_assoc()) {
    $tikets[] = $row;
}

echo json_encode($tikets);
?>