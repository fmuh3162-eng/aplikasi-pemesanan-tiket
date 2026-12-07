<?php
require_once 'koneksi.php';

$method = $_SERVER['REQUEST_METHOD'];

if ($method == 'GET') {
    $user_id = isset($_GET['user_id']) ? $_GET['user_id'] : null;
    if ($user_id) {
        $result = $conn->query("SELECT * FROM pemesanans WHERE user_id=$user_id ORDER BY id DESC");
    } else {
        $result = $conn->query("SELECT * FROM pemesanans ORDER BY id DESC");
    }
    $pesanans = [];
    while ($row = $result->fetch_assoc()) {
        $row['kursi'] = json_decode($row['kursi'] ?? '[]');
        $pesanans[] = $row;
    }
    echo json_encode($pesanans);
} elseif ($method == 'POST') {
    $data = json_decode(file_get_contents('php://input'), true);
    $user_id = $data['user_id'];
    $tiket_id = $data['tiket_id'];
    $tanggal = $data['tanggal'];
    $jumlah_penumpang = $data['jumlah_penumpang'];
    $kursi = json_encode($data['kursi']);
    $total_harga = $data['total_harga'];
    $metode_bayar = $data['metode_bayar'];
    $kode_booking = 'TRV' . time() . rand(100, 999);

    $sql = "INSERT INTO pemesanans (user_id, tiket_id, tanggal, jumlah_penumpang, kursi, total_harga, status, metode_bayar, kode_booking) 
            VALUES ($user_id, $tiket_id, '$tanggal', $jumlah_penumpang, '$kursi', $total_harga, 'sukses', '$metode_bayar', '$kode_booking')";
    
    if ($conn->query($sql)) {
        echo json_encode(['success' => true, 'kode_booking' => $kode_booking]);
    } else {
        echo json_encode(['success' => false, 'error' => $conn->error]);
    }
}
?>