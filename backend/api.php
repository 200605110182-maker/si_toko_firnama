<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$host = "localhost";
$user = "root";
$pass = "";
$db   = "db_toko_firnama";
$conn = mysqli_connect($host, $user, $pass, $db);

if (!$conn) {
    echo json_encode(["status" => false, "message" => "Koneksi DB gagal"]);
    exit;
}

$action = $_GET['action'] ?? '';
$input  = json_decode(file_get_contents("php://input"), true) ?? $_POST;

switch ($action) {
    // 1. LOGIN
    case 'login':
        $username = mysqli_real_escape_string($conn, $input['username'] ?? '');
        $password = $input['password'] ?? '';
        $q = mysqli_query($conn, "SELECT * FROM users WHERE username='$username' LIMIT 1");
        if ($row = mysqli_fetch_assoc($q)) {
            if ($password === $row['password_hash'] || password_verify($password, $row['password_hash'])) {
                echo json_encode([
                    "status" => true,
                    "message" => "Login berhasil",
                    "user" => [
                        "id_user" => (int)$row['id_user'],
                        "username" => $row['username'],
                        "nama_lengkap" => $row['nama_lengkap'],
                        "role" => $row['role']
                    ]
                ]);
                exit;
            }
        }
        echo json_encode(["status" => false, "message" => "Username atau password salah!"]);
        break;

    // 2. REGISTER
    case 'register':
        $nama = mysqli_real_escape_string($conn, $input['nama_lengkap'] ?? '');
        $user_reg = mysqli_real_escape_string($conn, $input['username'] ?? '');
        $pass_reg = mysqli_real_escape_string($conn, $input['password'] ?? '');
        $role = mysqli_real_escape_string($conn, $input['role'] ?? 'kasir');
        $cek = mysqli_query($conn, "SELECT id_user FROM users WHERE username='$user_reg'");
        if (mysqli_num_rows($cek) > 0) {
            echo json_encode(["status" => false, "message" => "Username sudah terdaftar!"]);
            exit;
        }
        $ok = mysqli_query($conn, "INSERT INTO users (username, password_hash, nama_lengkap, role) VALUES ('$user_reg', '$pass_reg', '$nama', '$role')");
        echo json_encode(["status" => $ok, "message" => $ok ? "Registrasi berhasil! Silakan login." : "Gagal mendaftar"]);
        break;

    // 3. DASHBOARD SUMMARY + NOTIFIKASI STOK MENIPIS
    case 'dashboard':
        $saldo = mysqli_fetch_assoc(mysqli_query($conn, "SELECT SUM(saldo_terkini) AS total FROM akun_kas"));
        $emas  = mysqli_fetch_assoc(mysqli_query($conn, "SELECT harga_pasar_per_gram, spread_persen FROM harga_emas ORDER BY id_harga DESC LIMIT 1"));
        $pos   = mysqli_fetch_assoc(mysqli_query($conn, "SELECT SUM(total_profit) AS profit FROM transaksi_pos WHERE DATE(created_at) = CURDATE()"));
        $q_low = mysqli_query($conn, "SELECT b.kode_barang, b.nama_barang, s.qty, s.batas_minimum FROM barang b JOIN stok_gudang s ON b.id_barang=s.id_barang WHERE s.qty <= s.batas_minimum");
        $notifs = [];
        while ($n = mysqli_fetch_assoc($q_low)) {
            $notifs[] = $n;
        }
        $q_akun = mysqli_query($conn, "SELECT * FROM akun_kas");
        $akuns = [];
        while ($a = mysqli_fetch_assoc($q_akun)) {
            $akuns[] = $a;
        }
        echo json_encode([
            "status" => true,
            "total_saldo" => (float)($saldo['total'] ?? 0),
            "profit_hari_ini" => (float)($pos['profit'] ?? 0),
            "harga_emas" => (float)($emas['harga_pasar_per_gram'] ?? 1450000),
            "spread_persen" => (float)($emas['spread_persen'] ?? 5.0),
            "akun_kas" => $akuns,
            "notifikasi_stok" => $notifs
        ]);
        break;

    // 4. UPDATE HARGA EMAS (OWNER)
    case 'update_emas':
        $harga = (float)($input['harga_pasar'] ?? 0);
        $spread = (float)($input['spread_persen'] ?? 5.0);
        $ok = mysqli_query($conn, "INSERT INTO harga_emas (harga_pasar_per_gram, spread_persen) VALUES ($harga, $spread)");
        echo json_encode(["status" => $ok, "message" => $ok ? "Harga emas diperbarui!" : "Gagal update emas"]);
        break;

    // 5. READ BARANG
    case 'barang':
        $q = mysqli_query($conn, "SELECT b.*, s.qty, s.batas_minimum FROM barang b LEFT JOIN stok_gudang s ON b.id_barang = s.id_barang ORDER BY b.id_barang ASC");
        $list = [];
        while ($r = mysqli_fetch_assoc($q)) {
            $list[] = $r;
        }
        echo json_encode(["status" => true, "data" => $list]);
        break;

    // 6. CREATE BARANG
    case 'tambah_barang':
        $kode = mysqli_real_escape_string($conn, $input['kode_barang']);
        $nama = mysqli_real_escape_string($conn, $input['nama_barang']);
        $sat  = mysqli_real_escape_string($conn, $input['satuan']);
        $beli = (float)$input['harga_beli'];
        $jual = (float)$input['harga_jual'];
        $qty  = (int)$input['qty'];
        $min  = (int)($input['batas_minimum'] ?? 5);
        mysqli_query($conn, "INSERT INTO barang (kode_barang, nama_barang, satuan, harga_beli, harga_jual) VALUES ('$kode','$nama','$sat',$beli,$jual)");
        $id_baru = mysqli_insert_id($conn);
        mysqli_query($conn, "INSERT INTO stok_gudang (id_barang, qty, batas_minimum) VALUES ($id_baru, $qty, $min)");
        echo json_encode(["status" => true, "message" => "Barang berhasil ditambahkan"]);
        break;

    // 7. UPDATE BARANG
    case 'edit_barang':
        $id   = (int)$input['id_barang'];
        $nama = mysqli_real_escape_string($conn, $input['nama_barang']);
        $sat  = mysqli_real_escape_string($conn, $input['satuan']);
        $beli = (float)$input['harga_beli'];
        $jual = (float)$input['harga_jual'];
        $qty  = (int)$input['qty'];
        $min  = (int)($input['batas_minimum'] ?? 5);
        mysqli_query($conn, "UPDATE barang SET nama_barang='$nama', satuan='$sat', harga_beli=$beli, harga_jual=$jual WHERE id_barang=$id");
        mysqli_query($conn, "UPDATE stok_gudang SET qty=$qty, batas_minimum=$min WHERE id_barang=$id");
        echo json_encode(["status" => true, "message" => "Data barang berhasil diperbarui"]);
        break;

    // 8. DELETE BARANG
    case 'hapus_barang':
        $id = (int)($input['id_barang'] ?? $_GET['id'] ?? 0);
        mysqli_query($conn, "DELETE FROM stok_gudang WHERE id_barang=$id");
        mysqli_query($conn, "DELETE FROM barang WHERE id_barang=$id");
        echo json_encode(["status" => true, "message" => "Barang berhasil dihapus"]);
        break;

    // 9. SIMPAN TRANSAKSI (POS, AGEN, KARET, EMAS)
    case 'simpan_pos':
        $id_user = (int)($input['id_user'] ?? 1);
        $id_barang = (int)$input['id_barang'];
        $qty = (int)$input['qty'];
        $b = mysqli_fetch_assoc(mysqli_query($conn, "SELECT harga_beli, harga_jual FROM barang WHERE id_barang=$id_barang"));
        $total = $b['harga_jual'] * $qty;
        $profit = ($b['harga_jual'] - $b['harga_beli']) * $qty;
        mysqli_query($conn, "INSERT INTO transaksi_pos (id_user, id_barang, qty, total_belanja, total_profit) VALUES ($id_user, $id_barang, $qty, $total, $profit)");
        mysqli_query($conn, "UPDATE stok_gudang SET qty = qty - $qty WHERE id_barang=$id_barang");
        mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini + $total WHERE jenis_akun='TUNAI' LIMIT 1");
        echo json_encode(["status" => true, "message" => "Transaksi POS tersimpan! Total: Rp " . number_format($total, 0, ',', '.')]);
        break;

    case 'simpan_agen':
        $id_user = (int)($input['id_user'] ?? 1);
        $id_akun = (int)$input['id_akun'];
        $jenis = mysqli_real_escape_string($conn, $input['jenis_trx']);
        $nominal = (float)$input['nominal'];
        $ket = mysqli_real_escape_string($conn, $input['keterangan'] ?? '');
        $akun = mysqli_fetch_assoc(mysqli_query($conn, "SELECT jenis_akun FROM akun_kas WHERE id_akun=$id_akun"));
        $tarif = ($akun['jenis_akun'] == 'BRILINK') ? 5000 : (($akun['jenis_akun'] == 'EWALLET') ? 3000 : 7000);
        $admin = max(1, ceil($nominal / 1000000)) * $tarif;
        mysqli_query($conn, "INSERT INTO transaksi_agen (id_user, id_akun, jenis_trx, nominal, biaya_admin, keterangan) VALUES ($id_user, $id_akun, '$jenis', $nominal, $admin, '$ket')");
        if ($jenis == 'TARIK_TUNAI') {
            mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini + $nominal WHERE id_akun=$id_akun");
            mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini - $nominal + $admin WHERE jenis_akun='TUNAI' LIMIT 1");
        } else {
            mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini - $nominal WHERE id_akun=$id_akun");
            mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini + $nominal + $admin WHERE jenis_akun='TUNAI' LIMIT 1");
        }
        echo json_encode(["status" => true, "message" => "Transaksi Agen tersimpan! Admin: Rp " . number_format($admin, 0, ',', '.')]);
        break;

    case 'simpan_karet':
        $id_user = (int)($input['id_user'] ?? 1);
        $jenis = mysqli_real_escape_string($conn, $input['jenis_karet']);
        $berat = (float)$input['berat_kg'];
        $harga = ($jenis == 'BELI_PETANI') ? 17000 : 18000;
        $total = $berat * $harga;
        mysqli_query($conn, "INSERT INTO transaksi_karet (id_user, jenis_trx, berat_kg, harga_per_kg, total_nilai) VALUES ($id_user, '$jenis', $berat, $harga, $total)");
        $op = ($jenis == 'BELI_PETANI') ? '-' : '+';
        mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini $op $total WHERE jenis_akun='TUNAI' LIMIT 1");
        echo json_encode(["status" => true, "message" => "Transaksi Karet tersimpan! Total: Rp " . number_format($total, 0, ',', '.')]);
        break;

    case 'simpan_emas':
        $id_user = (int)($input['id_user'] ?? 1);
        $jenis = mysqli_real_escape_string($conn, $input['jenis_emas']);
        $berat = (float)$input['berat_gram'];
        $kadar = mysqli_real_escape_string($conn, $input['kadar']);
        $he = mysqli_fetch_assoc(mysqli_query($conn, "SELECT harga_pasar_per_gram, spread_persen FROM harga_emas ORDER BY id_harga DESC LIMIT 1"));
        $harga_satuan = ($jenis == 'JUAL') ? $he['harga_pasar_per_gram'] * (1 + ($he['spread_persen']/100)) : $he['harga_pasar_per_gram'];
        $total = $berat * $harga_satuan;
        $pekerja = ($jenis == 'TAMBANG') ? $total * 0.60 : 0;
        $mesin   = ($jenis == 'TAMBANG') ? $total * 0.40 : 0;
        mysqli_query($conn, "INSERT INTO transaksi_emas (id_user, jenis_trx, berat_gram, kadar, harga_satuan, total_nilai, bagian_pekerja, bagian_mesin) VALUES ($id_user, '$jenis', $berat, '$kadar', $harga_satuan, $total, $pekerja, $mesin)");
        $op = ($jenis == 'JUAL') ? '+' : '-';
        mysqli_query($conn, "UPDATE akun_kas SET saldo_terkini = saldo_terkini $op $total WHERE jenis_akun='TUNAI' LIMIT 1");
        echo json_encode(["status" => true, "message" => "Transaksi Emas tersimpan! Total: Rp " . number_format($total, 0, ',', '.')]);
        break;

    // 10. LAPORAN & AUDIT TRAIL
    case 'laporan':
        $q = mysqli_query($conn, "
            SELECT 'POS Warung' AS modul, CONCAT('Qty: ', p.qty) AS detail, p.total_belanja AS nominal, p.created_at, u.nama_lengkap
            FROM transaksi_pos p JOIN users u ON p.id_user = u.id_user
            UNION ALL
            SELECT CONCAT('Agen (', a.jenis_trx, ')'), CONCAT('Admin: Rp ', FORMAT(a.biaya_admin,0)), a.nominal, a.created_at, u.nama_lengkap
            FROM transaksi_agen a JOIN users u ON a.id_user = u.id_user
            UNION ALL
            SELECT CONCAT('Karet (', k.jenis_trx, ')'), CONCAT(k.berat_kg, ' kg'), k.total_nilai, k.created_at, u.nama_lengkap
            FROM transaksi_karet k JOIN users u ON k.id_user = u.id_user
            UNION ALL
            SELECT CONCAT('Emas (', e.jenis_trx, ')'), CONCAT(e.berat_gram, ' gr | ', e.kadar), e.total_nilai, e.created_at, u.nama_lengkap
            FROM transaksi_emas e JOIN users u ON e.id_user = u.id_user
            ORDER BY created_at DESC LIMIT 30
        ");
        $rows = [];
        while ($r = mysqli_fetch_assoc($q)) {
            $rows[] = $r;
        }
        echo json_encode(["status" => true, "data" => $rows]);
        break;

    default:
        echo json_encode(["status" => true, "message" => "API SI Toko Firnama Aktif"]);
}
?>
