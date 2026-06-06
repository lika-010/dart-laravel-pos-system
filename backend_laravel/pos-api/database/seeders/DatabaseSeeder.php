<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@gmail.com'],
            [
                'name' => 'Admin',
                'password' => 'password123',
                'role' => 'admin',
            ]
        );

        User::updateOrCreate(
            ['email' => 'sale@gmail.com'],
            [
                'name' => 'Sale User',
                'password' => 'password123',
                'role' => 'sale',
            ]
        );

        User::updateOrCreate(
            ['email' => 'test@example.com'],
            [
                'name' => 'Test User',
                'password' => 'password',
            ]
        );

        $category = Category::firstOrCreate(['name' => 'General']);

        Product::updateOrCreate(
            ['name' => 'Example Product'],
            [
                'category_id' => $category->id,
                'description' => 'A sample product for the POS demo.',
                'price' => 9.99,
                'stock' => 50,
            ]
        );

        Product::updateOrCreate(
            ['name' => 'Coffee'],
            [
                'category_id' => $category->id,
                'description' => 'Hot brewed coffee.',
                'price' => 3.50,
                'stock' => 100,
            ]
        );
    }
}
