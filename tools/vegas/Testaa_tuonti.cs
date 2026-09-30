// Parserien regressiot, ei avaa Vegasia tai muuta projektia.
using System;
using System.Collections.Generic;
using System.Reflection;

public static class Tuontitestit
{
    private static int count;
    private static void Eq(bool value, string message)
    { if (!value) throw new Exception(message); count++; }
    private static void Bad(Action action)
    {
        try { action(); } catch (FormatException) { count++; return; }
        throw new Exception("Virheellinen syöte hyväksyttiin");
    }
    public static void Main(string[] args)
    {
        AppDomain.CurrentDomain.AssemblyResolve += delegate(object sender, ResolveEventArgs e)
        { return e.Name.StartsWith("ScriptPortal.Vegas,") ? Assembly.LoadFrom(args[0]) : null; };
        Run();
    }
    private static void Run()
    {
#if REPLIIKIT
        List<ElokuvaRivi> rows = EntryPoint.LueLabel(new string[] {"\uFEFF0.125\t1.625\tÄiti – locked", "2\t4\tToinen\trepliikki"}, 10);
        Eq(rows.Count == 2, "Repliikkien määrä");
        Eq(rows[0].Alku == 10.125 && rows[0].Kesto == 1.5 && rows[0].Alue, "Repliikin aika ja alue");
        Eq(rows[0].Nimi == "Äiti – locked", "Unicode");
        Eq(rows[1].Nimi == "Toinen\trepliikki", "Tekstin tabulaattori säilyy");
        Bad(delegate { EntryPoint.LueLabel(new string[] { "1\t0\tväärin" }, 0); });
        Bad(delegate { EntryPoint.LueLabel(new string[] { "1\t1\tpistemerkki" }, 0); });
        Bad(delegate { EntryPoint.LueLabel(new string[] { "NaN\t2\tväärin" }, 0); });
        Bad(delegate { EntryPoint.LueLabel(new string[] { "1 2 väärin" }, 0); });
        Bad(delegate { EntryPoint.LueLabel(new string[] { "0\t1\tväärin" }, -1); });
#else
        string header = "aika_s;kesto_s;nimi;hakusana_en;huomio";
        List<ElokuvaRivi> rows = EntryPoint.LueCsv(new string[] {
            "\uFEFF" + header,
            "1.125;0.500;valo;switch off;Äiti",
            "2.125;0.501;askeleet;walking footsteps;\"Kettu; sanoi \"\"ei\"\"\"" }, 10);
        Eq(rows.Count == 2, "CSV-rivien määrä");
        Eq(rows[0].Alku == 11.125 && rows[0].Kesto == 0.5 && !rows[0].Alue, "0.5 s on Marker");
        Eq(rows[1].Alku == 12.125 && rows[1].Alue, "Yli 0.5 s on Region");
        Eq(rows[1].Nimi == "walking footsteps – Kettu; sanoi \"ei\"", "Lainaus, puolipiste ja nimimuoto");
        Bad(delegate { EntryPoint.LueCsv(new string[] {"12:00 Studio: " + header}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"1;0;a;b;\"sulkematon"}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"1;0;a;b;c;liikaa"}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"NaN;0;a;b;c"}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"1;-1;a;b;c"}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"1,5;0;a;b;c"}, 0); });
        Bad(delegate { EntryPoint.LueCsv(new string[] {header,"0;0;a;b;c"}, -1); });
        Eq(EntryPoint.LueCsv(new string[] {header,"-1;0;a;b;c"}, 2)[0].Alku == 1, "Alkusiirto voi korjata negatiivisen kohtausajan");
#endif
        Console.WriteLine("VEGAS-tuonnin parserit OK (" + count + " tarkistusta)");
    }
}
