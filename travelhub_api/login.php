<?php
require_once 'koneksi.php';

$email = $_POST['email'];
$password = md5($_POST['password']);

$result = $conn->query("SELECT id, username, email, role FROM users WHERE email='$email' AND password='$password' LIMIT 1");

if ($result && $result->num_rows > 0) {
    $user = $result->fetch_assoc();
    echo json_encode([
        'success' => true,
        'user_id' => $user['id'],
        'username' => $user['username'],
        'email' => $user['email'],
        'role' => $user['role']
    ]);
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Email atau password salah'
    ]);
}
?>