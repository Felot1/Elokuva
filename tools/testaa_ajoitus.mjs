// Ajaa oikean Luau-ytimen testit ilman Robloxia. Palvelut ja toimintojen sivuvaikutukset ovat testituplia.
// Käyttö: node tools/testaa_ajoitus.mjs /polku/luau
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
const suite = process.argv[3] || 'ajoitus';
if (!['ajoitus', 'turvarajat', 'reitinhaku', 'pinnat', 'kehys', 'muokkaus', 'studiokorjaukset', 'poosit', 'kuvarytmi'].includes(suite)) throw new Error('Tuntematon testi: ' + suite);
let source = read((suite === 'kuvarytmi' ? 'tests' : 'tools') + '/testaa_' + suite + '.luau');
source = source.replace(/^-- OHJAUS\r?$/m, () => read('src/ReplicatedStorage/Elokuva/Ohjaustarkistus.luau'));
source = source.replace('-- MUOKKAUS', () => read('src/ReplicatedStorage/Elokuva/KohtausMuokkaus.luau'));
source = source.replace('-- KEHYS', () => read('src/ReplicatedStorage/Elokuva/Kehys.luau'));
source = source.replace('-- KIRJASTO', () => read('src/ReplicatedStorage/Elokuva/Kirjasto.luau'));
source = source.replace('-- YDIN', () => read('src/ReplicatedStorage/Elokuva/init.luau'));
source = source.replace('-- AJOITUS', () => read('src/ReplicatedStorage/Elokuva/Ajoitus.luau'));
source = source.replace('-- KAMERA', () => read('src/ReplicatedStorage/Elokuva/Kamera.luau')
	.replace('require(script.Parent.Kehys)', () => '(function()\n' + read('src/ReplicatedStorage/Elokuva/Kehys.luau') + '\nend)()'));
source = source.replace('-- ILMAISU', () => read('src/ReplicatedStorage/Elokuva/Ilmaisu.luau'));
source = source.replace(/^-- LAVASTE\r?$/m, () => read('src/ReplicatedStorage/Elokuva/Lavaste.luau'));
source = source.replace('-- KUVATARKASTUS', () => read('src/ReplicatedStorage/Elokuva/Kuvatarkastus.luau'));
// Moduulien oikea lähde myös testituplien ympäristössä; ei Robloxin script/requirea.
const tormaykset = '(function()\n' + read('src/ReplicatedStorage/Elokuva/Tormaykset.luau') + '\nend)()';
const tarkistustila = '(function()\n' + read('src/ReplicatedStorage/Elokuva/Tarkistustila.luau')
	.replace('require(script.Parent.Tormaykset)', () => tormaykset) + '\nend)()';
source = source.replace('-- TORMAYKSET', () => read('src/ReplicatedStorage/Elokuva/Tormaykset.luau'));
source = source.replace('-- TARKISTUSTILA', () => read('src/ReplicatedStorage/Elokuva/Tarkistustila.luau')
	.replace('require(script.Parent.Tormaykset)', 'Tormaykset'));
source = source.replace('-- KEHO', () => read('src/ReplicatedStorage/Elokuva/Keho.luau')
	.replace('require(script.Parent.Tormaykset)', () => tormaykset)
	.replace('require(script.Parent.Tarkistustila)', () => tarkistustila));
source = source.replace('-- LAVASTEPAKETTI', () => read('src/ReplicatedStorage/Elokuva/Lavastepaketti.luau'));
source = source.replace('-- AANILISTA', () => read('src/ReplicatedStorage/Elokuva/Aanilista.luau'));
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'elokuva-ajoitus-'));
const file = path.join(dir, 'ajoitus.luau');
try {
	fs.writeFileSync(file, source);
	const result = spawnSync(process.argv[2] || 'luau', [file], { stdio: 'inherit' });
	if (result.error) throw result.error;
	process.exitCode = result.status ?? 1;
} finally {
	fs.unlinkSync(file);
	fs.rmdirSync(dir);
}
