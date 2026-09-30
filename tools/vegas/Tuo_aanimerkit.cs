// VEGAS Pro 23: Tools > Scripting > Run Script. Vain ScriptPortal.Vegas ja .NET.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Windows.Forms;
using ScriptPortal.Vegas;

public class EntryPoint
{
    public void FromVegas(Vegas vegas)
    {
        try
        {
            using (OpenFileDialog dialog = new OpenFileDialog())
            {
                dialog.Title = "Tuo Elokuva-äänimerkit";
                dialog.Filter = "Elokuva CSV (*.csv)|*.csv|Kaikki tiedostot (*.*)|*.*";
                if (dialog.ShowDialog() != DialogResult.OK) return;
                double offset;
                if (!ElokuvaTuonti.KysySiirto(out offset)) return;
                List<ElokuvaRivi> rows = LueCsv(File.ReadAllLines(dialog.FileName, Encoding.UTF8), offset);
                ElokuvaTuonti.Lisaa(vegas, rows);
            }
        }
        catch (Exception e) { MessageBox.Show(e.Message, "Äänimerkkien tuonti epäonnistui"); }
    }

    public static List<ElokuvaRivi> LueCsv(string[] lines, double offset)
    {
        List<ElokuvaRivi> result = new List<ElokuvaRivi>();
        bool header = false;
        for (int i = 0; i < lines.Length; i++)
        {
            string line = lines[i].TrimStart('\uFEFF');
            if (String.IsNullOrWhiteSpace(line)) continue;
            if (!header)
            {
                if (line.Trim() != "aika_s;kesto_s;nimi;hakusana_en;huomio")
                    throw new FormatException("Rivi " + (i + 1) + ": CSV-otsake puuttuu. Kopioi vain CSV ilman Outputin aikaleimaa.");
                header = true;
                continue;
            }
            List<string> f = Kentat(line, i + 1);
            if (f.Count != 5) throw new FormatException("Rivi " + (i + 1) + ": tarvitaan viisi puolipisteellä eroteltua kenttää.");
            double start = ElokuvaTuonti.Luku(f[0], i + 1);
            double duration = ElokuvaTuonti.Luku(f[1], i + 1);
            ElokuvaTuonti.TarkistaAika(start, duration, offset, i + 1);
            if (String.IsNullOrWhiteSpace(f[3])) throw new FormatException("Rivi " + (i + 1) + ": hakusana_en puuttuu.");
            result.Add(new ElokuvaRivi(start + offset, duration, f[3] + " – " + f[4], duration > 0.5));
        }
        if (!header) throw new FormatException("CSV on tyhjä.");
        return result;
    }

    public static List<string> Kentat(string line, int number)
    {
        List<string> fields = new List<string>();
        StringBuilder value = new StringBuilder();
        bool quoted = false, closed = false;
        for (int i = 0; i < line.Length; i++)
        {
            char c = line[i];
            if (quoted)
            {
                if (c == '"')
                {
                    if (i + 1 < line.Length && line[i + 1] == '"') { value.Append('"'); i++; }
                    else { quoted = false; closed = true; }
                }
                else value.Append(c);
            }
            else if (c == ';') { fields.Add(value.ToString()); value.Length = 0; closed = false; }
            else if (c == '"' && value.Length == 0 && !closed) quoted = true;
            else if (c == '"' || closed) throw new FormatException("Rivi " + number + ": virheellinen CSV-lainaus.");
            else value.Append(c);
        }
        if (quoted) throw new FormatException("Rivi " + number + ": sulkematon CSV-lainaus.");
        fields.Add(value.ToString());
        return fields;
    }
}

// Sama pieni apuosa sisältyy kumpaankin itsenäisesti ajettavaan .cs-skriptiin.
public class ElokuvaRivi
{
    public double Alku, Kesto;
    public string Nimi;
    public bool Alue;
    public ElokuvaRivi(double alku, double kesto, string nimi, bool alue)
    { Alku = alku; Kesto = kesto; Nimi = nimi; Alue = alue; }
}

public static class ElokuvaTuonti
{
    public static double Luku(string text, int row)
    {
        double value;
        if (!Double.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out value)
            || Double.IsNaN(value) || Double.IsInfinity(value))
            throw new FormatException("Rivi " + row + ": virheellinen sekuntiluku '" + text + "'. Käytä desimaalipistettä.");
        return value;
    }

    public static void TarkistaAika(double start, double duration, double offset, int row)
    {
        double end = start + offset + duration;
        if (Double.IsNaN(offset) || Double.IsInfinity(offset) || duration < 0 || start + offset < 0
            || Double.IsNaN(end) || Double.IsInfinity(end) || end > TimeSpan.MaxValue.TotalSeconds)
            throw new FormatException("Rivi " + row + ": negatiivinen kesto, aikajanan alku alittuu tai aika on liian suuri.");
    }

    public static bool KysySiirto(out double offset)
    {
        using (Form form = new Form())
        using (NumericUpDown number = new NumericUpDown())
        {
            form.Text = "Videon alkusiirto";
            form.ClientSize = new System.Drawing.Size(390, 115);
            form.FormBorderStyle = FormBorderStyle.FixedDialog;
            form.StartPosition = FormStartPosition.CenterScreen;
            form.MinimizeBox = form.MaximizeBox = false;
            Label label = new Label();
            label.Text = "Lisää kaikkiin aikoihin (sekuntia):";
            label.SetBounds(12, 12, 365, 22);
            number.DecimalPlaces = 3; number.Minimum = -864000; number.Maximum = 864000;
            number.Increment = 0.1M; number.SetBounds(12, 38, 180, 24);
            Button ok = new Button(); ok.Text = "Tuo"; ok.DialogResult = DialogResult.OK; ok.SetBounds(210, 75, 75, 25);
            Button cancel = new Button(); cancel.Text = "Peruuta"; cancel.DialogResult = DialogResult.Cancel; cancel.SetBounds(295, 75, 80, 25);
            form.Controls.AddRange(new Control[] { label, number, ok, cancel });
            form.AcceptButton = ok; form.CancelButton = cancel;
            bool accepted = form.ShowDialog() == DialogResult.OK;
            offset = (double)number.Value;
            return accepted;
        }
    }

    private static string Yhdista(string oldLabel, string label)
    {
        // Samassa kohdassa voi jo olla merkki. Säilytä kaikki nimet ja vältä uudelleentuonnin duplikaatit.
        if ((" | " + (oldLabel ?? "") + " | ").Contains(" | " + label + " | ")) return oldLabel;
        return String.IsNullOrEmpty(oldLabel) ? label : oldLabel + " | " + label;
    }

    public static void Lisaa(Vegas vegas, List<ElokuvaRivi> rows)
    {
        int added = 0, combined = 0;
        List<Action> rollback = new List<Action>();
        using (UndoBlock undo = new UndoBlock(vegas.Project, "Tuo Elokuva-merkit"))
        {
            try
            {
                foreach (ElokuvaRivi row in rows)
                {
                    Timecode start = ProjectTimecode.FromSeconds(vegas.Project, row.Alku);
                    if (row.Alue)
                    {
                        Timecode duration = ProjectTimecode.FromSeconds(vegas.Project, row.Kesto);
                        Region existing = null;
                        foreach (Region r in vegas.Project.Regions) if (r.Position == start) { existing = r; break; }
                        if (existing != null)
                        {
                            Region saved = existing; string label = existing.Label; Timecode length = existing.Length;
                            rollback.Add(delegate { saved.Label = label; saved.Length = length; });
                            existing.Label = Yhdista(label, row.Nimi);
                            if (duration > existing.Length) existing.Length = duration;
                            combined++;
                        }
                        else
                        {
                            Region region = new Region(start, duration, row.Nimi);
                            vegas.Project.Regions.Add(region);
                            rollback.Add(delegate { vegas.Project.Regions.Remove(region); }); added++;
                        }
                    }
                    else
                    {
                        Marker existing = null;
                        foreach (Marker m in vegas.Project.Markers) if (m.Position == start) { existing = m; break; }
                        if (existing != null)
                        {
                            Marker saved = existing; string label = existing.Label;
                            rollback.Add(delegate { saved.Label = label; });
                            existing.Label = Yhdista(label, row.Nimi); combined++;
                        }
                        else
                        {
                            Marker marker = new Marker(start, row.Nimi);
                            vegas.Project.Markers.Add(marker);
                            rollback.Add(delegate { vegas.Project.Markers.Remove(marker); }); added++;
                        }
                    }
                }
            }
            catch
            {
                for (int i = rollback.Count - 1; i >= 0; i--) rollback[i]();
                throw;
            }
        }
        vegas.UpdateUI();
        MessageBox.Show(rows.Count + " riviä käsitelty. Uusia merkkejä/alueita: " + added + ". Samassa alkukohdassa yhdistetty: " + combined
            + ".\nSamanaikaiset nimet säilyvät | -eroteltuina; alue kattaa pisimmän keston. Ctrl+Z peruu tuonnin.", "Elokuva-tuonti");
    }
}
