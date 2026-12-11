<?php

namespace Database\Seeders;

use App\Models\Municipality;
use App\Models\Province;
use Illuminate\Database\Seeder;

class AngolaLocationsSeeder extends Seeder
{
    public function run(): void
    {
        $catalog = [
            ['code' => 'BGO', 'name' => 'Bengo', 'municipalities' => ['Dande', 'Ambriz', 'Bula Atumba', 'Dembos', 'Nambuangongo', 'Pango Aluquém']],
            ['code' => 'BGU', 'name' => 'Benguela', 'municipalities' => ['Benguela', 'Lobito', 'Catumbela', 'Baía Farta', 'Balombo', 'Bocoio', 'Caimbambo', 'Chongorói', 'Cubal', 'Ganda']],
            ['code' => 'BIE', 'name' => 'Bié', 'municipalities' => ['Cuito', 'Andulo', 'Camacupa', 'Catabola', 'Chinguar', 'Chitembo', 'Cuemba', 'Cunhinga', 'Nharea']],
            ['code' => 'CAB', 'name' => 'Cabinda', 'municipalities' => ['Cabinda', 'Belize', 'Buco-Zau', 'Cacongo']],
            ['code' => 'CCU', 'name' => 'Cuando Cubango', 'municipalities' => ['Menongue', 'Calai', 'Cuangar', 'Cuchi', 'Cuito Cuanavale', 'Dirico', 'Mavinga', 'Nancova', 'Rivungo']],
            ['code' => 'CNO', 'name' => 'Cuanza Norte', 'municipalities' => ['Cazengo', 'Ambaca', 'Banga', 'Bolongongo', 'Cambambe', 'Golungo Alto', 'Gonguembo', 'Lucala', 'Quiculungo', 'Samba Cajú']],
            ['code' => 'CSU', 'name' => 'Cuanza Sul', 'municipalities' => ['Sumbe', 'Amboim', 'Cassongue', 'Cela', 'Conda', 'Ebo', 'Libolo', 'Mussende', 'Porto Amboim', 'Quibala', 'Quilenda', 'Seles']],
            ['code' => 'CNN', 'name' => 'Cunene', 'municipalities' => ['Cuanhama', 'Cahama', 'Curoca', 'Cuvelai', 'Namacunde', 'Ombadja']],
            ['code' => 'HUA', 'name' => 'Huambo', 'municipalities' => ['Huambo', 'Bailundo', 'Caála', 'Cachiungo', 'Chicala-Choloanga', 'Chinjenje', 'Ecunha', 'Londuimbali', 'Longonjo', 'Mungo', 'Ucuma']],
            ['code' => 'HUI', 'name' => 'Huíla', 'municipalities' => ['Lubango', 'Caconda', 'Cacula', 'Caluquembe', 'Chiange', 'Chibia', 'Chicomba', 'Chipindo', 'Cuvango', 'Humpata', 'Jamba', 'Matala', 'Quilengues', 'Quipungo']],
            ['code' => 'LUA', 'name' => 'Luanda', 'municipalities' => ['Luanda', 'Talatona', 'Kilamba Kiaxi', 'Belas', 'Viana', 'Cazenga', 'Cacuaco', 'Icolo e Bengo', 'Quiçama']],
            ['code' => 'LNO', 'name' => 'Lunda Norte', 'municipalities' => ['Chitato', 'Cambulo', 'Capenda-Camulemba', 'Caungula', 'Cuango', 'Cuílo', 'Lóvua', 'Lubalo', 'Lucapa', 'Xá-Muteba']],
            ['code' => 'LSU', 'name' => 'Lunda Sul', 'municipalities' => ['Saurimo', 'Cacolo', 'Dala', 'Muconda']],
            ['code' => 'MAL', 'name' => 'Malanje', 'municipalities' => ['Malanje', 'Cacuso', 'Calandula', 'Cambundi-Catembo', 'Cangandala', 'Caombo', 'Cuaba Nzogo', 'Cunda-Dia-Baze', 'Luquembo', 'Marimba', 'Massango', 'Mucari', 'Quela', 'Quirima']],
            ['code' => 'MOX', 'name' => 'Moxico', 'municipalities' => ['Moxico', 'Alto Zambeze', 'Bundas', 'Camanongue', 'Léua', 'Luacano', 'Luau', 'Luchazes', 'Cameia']],
            ['code' => 'NAM', 'name' => 'Namibe', 'municipalities' => ['Moçâmedes', 'Bibala', 'Camucuio', 'Tômbwa', 'Virei']],
            ['code' => 'UIG', 'name' => 'Uíge', 'municipalities' => ['Uíge', 'Alto Cauale', 'Ambuíla', 'Bembe', 'Buengas', 'Bungo', 'Damba', 'Milunga', 'Mucaba', 'Negage', 'Puri', 'Quimbele', 'Quitexe', 'Sanza Pombo', 'Songo', 'Zombo']],
            ['code' => 'ZAI', 'name' => 'Zaire', 'municipalities' => ['Mbanza Kongo', 'Cuimba', 'Nóqui', 'Nzeto', 'Soyo', 'Tomboco']],
        ];

        foreach ($catalog as $entry) {
            $province = Province::query()->updateOrCreate(
                ['code' => $entry['code']],
                ['name' => $entry['name'], 'is_active' => true]
            );

            foreach ($entry['municipalities'] as $municipalityName) {
                Municipality::query()->updateOrCreate(
                    ['province_id' => $province->id, 'name' => $municipalityName],
                    ['is_active' => true]
                );
            }
        }
    }
}
