// Ajaa oikean Luau-ytimen testit ilman Robloxia. Palvelut ja toimintojen sivuvaikutukset ovat testituplia.
// Käyttö: node tools/testaa_ajoitus.mjs /polku/luau
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
const root = path.resolve(import.meta.dirname, '..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');
let source = read('tools/testaa_ajoitus.luau');
source = source.replace('-- KIRJASTO', () => read('src/ReplicatedStorage/Elokuva/Kirjasto.luau'));
source = source.replace('-- YDIN', () => read('src/ReplicatedStorage/Elokuva/init.luau'));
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
