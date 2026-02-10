<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        DB::table('users')->insert([
            [
                'username' => 'admin',
                'email' => 'admin@contidiario.com',
                'password' => Hash::make('admin123'),
                'role' => 'admin',
                'full_name' => 'Administrador',
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);


         DB::table('users')->insert([
            [
                'username' => 'guest',
                'email' => 'johnnlopezt@gmail.com',
                'password' => Hash::make('2929jj'),
                'role' => 'user',
                'full_name' => 'Usuario',
                'is_active' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);

    }

    

}
