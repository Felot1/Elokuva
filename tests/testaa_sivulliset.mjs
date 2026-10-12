// Ajaa oikeat kolme moduulia Luau-ymparistossa ilman Roblox Studion assetteja.
// Kaytto: node tests/testaa_sivulliset.mjs C:/.../luau.exe
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const juuri = path.resolve(import.meta.dirname, '..');
const lahde = nimi => fs.readFileSync(path.join(juuri, 'src/ReplicatedStorage/Elokuva', nimi + '.luau'), 'utf8');
let testit = fs.readFileSync(path.join(juuri, 'tests/testaa_sivulliset.luau'), 'utf8');
testit = testit.replace('-- KIRJASTO', lahde('Kirjasto'));
testit = testit.replace('-- KEHO', lahde('Keho')
    .replace('require(script.Parent.Tormaykset)', '{}')
    .replace('require(script.Parent.Tarkistustila)', '{}'));
testit = testit.replace('-- AANILISTA', lahde('Aanilista'));
const hakemisto = fs.mkdtempSync(path.join(os.tmpdir(), 'elokuva-sivulliset-'));
const polku = path.join(hakemisto, 'testaa_sivulliset.luau');
try {
    fs.writeFileSync(polku, testit);
    const tulos = spawnSync(process.argv[2] || 'luau', [polku], { stdio: 'inherit' });
    if (tulos.error) throw tulos.error;
    process.exitCode = tulos.status ?? 1;
} finally {
    fs.rmSync(hakemisto, { recursive: true, force: true });
}
