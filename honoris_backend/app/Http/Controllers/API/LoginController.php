<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LoginController extends Controller
{
    public function login(Request $request)
    {
        $username = trim($request->input('username'));
        $password = trim($request->input('password'));

        // Validasi input
        if (empty($username) || empty($password)) {
            return response()->json([
                'success' => false,
                'message' => 'Username dan password wajib diisi',
            ], 400);
        }

        // Cari user di tabel user (case insensitive)
        $user = DB::table('user')
            ->whereRaw('BINARY nm_user = ?', [$username])
            ->whereRaw('BINARY password = ?', [$password])
            ->first();

        if ($user) {
            // Token dummy, bisa diganti JWT jika perlu
            $token = base64_encode($user->id_user . '|' . $user->nm_user);

            // Ambil summary dashboard (copy dari HomeController)
            $tanggal = date('Y-m-d');
            $totalProduk = DB::table('table_transak')
                ->where('transtype', 2)
                ->distinct('itemid')
                ->count('itemid');
            $stokRendah = DB::table('table_transak')
                ->select('itemid', DB::raw('SUM(qty) as total_qty'))
                ->groupBy('itemid')
                ->havingRaw('SUM(qty) < 10')
                ->get()
                ->count();
            $transaksiTanggal = DB::table('table_transak')
                ->whereDate('transdate', $tanggal)
                ->count();
            $totalTransaksiTanggal = DB::table('table_transak')
                ->whereDate('transdate', $tanggal)
                ->sum('qty');

            $role = $user->level ?? '';

            // Analisis tipe user berdasarkan level (tanpa case sensitive)
            $isAdmin = strtolower($role) === 'admin';
            $isUser = strtolower($role) === 'user';
            $isEpte = strtolower($role) === 'epte';

            // Ambil semua user dan admin dari database
            $allUsers = DB::table('user')
                ->select('id_user as id', 'nm_user as username', 'nm_user as name', 'level')
                ->get();

            // Seleksi tanpa case sensitive
            $admins = $allUsers->filter(function ($u) {
                return strtolower($u->level) === 'admin';
            })->values();

            $users = $allUsers->filter(function ($u) {
                return strtolower($u->level) === 'user';
            })->values();

            $epteUsers = $allUsers->filter(function ($u) {
                return strtolower($u->level) === 'epte';
            })->values();

            return response()->json([
                'success' => true,
                'role' => $role,
                'is_admin' => $isAdmin,
                'is_user' => $isUser,
                'is_epte' => $isEpte,
                'user' => [
                    'id' => $user->id_user,
                    'username' => $user->nm_user,
                    'name' => $user->nm_user,
                    'level' => $role,
                    'token' => $token,
                ],
                'dashboard' => [
                    'total_produk' => $totalProduk,
                    'stok_rendah' => $stokRendah,
                    'transaksi_tanggal' => $transaksiTanggal,
                    'total_transaksi_tanggal' => $totalTransaksiTanggal,
                ],
                'admins' => $admins,
                'users' => $users,
                'epte_users' => $epteUsers,
            ]);
        } else {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah',
            ], 401);
        }
    }
}
