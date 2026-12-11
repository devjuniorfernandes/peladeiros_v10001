<?php

namespace Database\Seeders;

use App\Models\Field;
use App\Models\Municipality;
use App\Models\Province;
use Illuminate\Database\Seeder;

class FieldsSeeder extends Seeder
{
    public function run(): void
    {
        $luanda = Province::query()->where('code', 'LUA')->first();
        if (! $luanda) {
            return;
        }

        $defaults = [
            ['name' => 'Campo do Kilamba', 'municipality' => 'Kilamba Kiaxi', 'address' => 'Centralidade do Kilamba, Luanda'],
            ['name' => 'Campo da Cidadela', 'municipality' => 'Luanda', 'address' => 'Cidadela Desportiva, Luanda'],
            ['name' => 'Campo do Prenda', 'municipality' => 'Luanda', 'address' => 'Bairro Prenda, Luanda'],
            ['name' => 'Campo de Talatona', 'municipality' => 'Talatona', 'address' => 'Talatona, Luanda'],
            ['name' => 'Campo do Rocha Pinto', 'municipality' => 'Luanda', 'address' => 'Rocha Pinto, Luanda'],
            ['name' => 'Campo de Viana', 'municipality' => 'Viana', 'address' => 'Sede de Viana, Luanda'],
        ];

        foreach ($defaults as $item) {
            $municipality = Municipality::query()
                ->where('province_id', $luanda->id)
                ->where('name', $item['municipality'])
                ->first();

            if (! $municipality) {
                continue;
            }

            Field::query()->updateOrCreate(
                [
                    'name' => $item['name'],
                    'province_id' => $luanda->id,
                    'municipality_id' => $municipality->id,
                ],
                [
                    'address' => $item['address'],
                    'is_verified' => true,
                ]
            );
        }
    }
}
