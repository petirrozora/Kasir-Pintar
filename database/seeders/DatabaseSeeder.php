<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Category;
use App\Models\Product;
use App\Models\Stock;
use App\Models\CashTransaction;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // ==========================================
        // 1. AKUN PENGGUNA
        // ==========================================

        $owner = User::updateOrCreate(
            ['username' => 'owner'],
            [
                'name' => 'Owner Konter Chania',
                'password' => Hash::make('password'),
                'role' => 'owner',
                'is_active' => true,
            ]
        );

        $admin = User::updateOrCreate(
            ['username' => 'admin'],
            [
                'name' => 'Admin Konter Chania',
                'password' => Hash::make('password'),
                'role' => 'admin',
                'is_active' => true,
            ]
        );

        User::updateOrCreate(
            ['username' => 'kasir'],
            [
                'name' => 'Kasir Konter Chania',
                'password' => Hash::make('password'),
                'role' => 'employee',
                'is_active' => true,
            ]
        );

        // ==========================================
        // 2. KATEGORI PRODUK
        // ==========================================

        $categoryNames = [
            'Aksesoris',
            'Charger',
            'Kabel',
            'Audio',
        ];

        $cats = collect($categoryNames)->mapWithKeys(
            function ($name) {
                $category = Category::updateOrCreate(
                    ['name' => $name],
                    ['is_active' => true]
                );

                return [$name => $category];
            }
        );

        // ==========================================
        // 3. DATA PRODUK
        // ==========================================

        $items = [
            ['Charger 20W', 'CHG-001', 'Charger', 85000, 120000, 8, 25],
            ['Kabel USB-C 1m', 'KBL-001', 'Kabel', 30000, 50000, 10, 40],
            ['Headset Wired', 'AUD-001', 'Audio', 55000, 85000, 5, 15],
            ['Powerbank 10000mAh', 'PWB-001', 'Aksesoris', 110000, 150000, 5, 20],
            ['Adaptor Lightning', 'CHG-002', 'Charger', 60000, 90000, 5, 12],
            ['Kabel Lightning 1m', 'KBL-002', 'Kabel', 35000, 60000, 8, 30],
        ];

        foreach ($items as [$name, $code, $cat, $buy, $sell, $min, $qty]) {

            $product = Product::updateOrCreate(
                ['product_code' => $code],
                [
                    'category_id' => $cats[$cat]->id,
                    'name' => $name,
                    'unit' => 'pcs',
                    'purchase_price' => $buy,
                    'selling_price' => $sell,
                    'status' => 'active',
                    'created_by' => $owner->id,
                ]
            );

            // ==========================================
            // 4. STOK PRODUK
            // ==========================================

            Stock::updateOrCreate(
                ['product_id' => $product->id],
                [
                    'quantity' => $qty,
                    'minimum_stock' => $min,
                ]
            );
        }

        // ==========================================
        // 5. TRANSAKSI KAS DEMO
        // ==========================================

        CashTransaction::updateOrCreate(
            [
                'description' => 'Pembelian perlengkapan konter',
                'category' => 'Operasional',
                'transaction_date' => today()->toDateString(),
            ],
            [
                'type' => 'expense',
                'amount' => 250000,
                'created_by' => $admin->id,
            ]
        );

        CashTransaction::updateOrCreate(
            [
                'description' => 'Modal awal',
                'category' => 'Modal',
                'transaction_date' => today()->subDays(3)->toDateString(),
            ],
            [
                'type' => 'income',
                'amount' => 1000000,
                'created_by' => $admin->id,
            ]
        );
    }
}
