<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = [
            [
                'name' => 'Hogar',
                'icon' => 'home',
                'color' => '#4CAF50',
                'created_by' => 1, // Admin user
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Lujo',
                'icon' => 'diamond',
                'color' => '#9C27B0',
                'created_by' => 1,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Salida',
                'icon' => 'local_cafe',
                'color' => '#FF9800',
                'created_by' => 1,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Emergencia',
                'icon' => 'local_hospital',
                'color' => '#F44336',
                'created_by' => 1,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Recibos',
                'icon' => 'receipt',
                'color' => '#2196F3',
                'created_by' => 1,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'name' => 'Crédito',
                'icon' => 'credit_card',
                'color' => '#607D8B',
                'created_by' => 1,
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ];

        DB::table('categories')->insert($categories);
    }
}
