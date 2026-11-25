# BAC informatică papers for the "Subiecte BAC" tab (lib/bac_papers.dart).
# Sources (2026-11-25): the official zips on subiecte2024/2025/2026.edu.ro (each year's
# mirror) and subiecte.edu.ro/2027; Wayback copies of subiecte.edu.ro for 2019–2023;
# ROCNEE (colaborare.rocnee.eu/files/testeantrenament/) for the 2020/2021 training tests;
# pbinfo (new.pbinfo.ro/resurse/9dc152/examene/<year>/) for 2020 model/sessions and the
# 2022/2023 August papers (variant numbers matched to sessions by Subiectul III).
# Usage: python3 tool/bac/papers.py <download dir with st/ pb/ r20/> <repo>
import glob, json, os, re, shutil, sys
S, REPO = sys.argv[1], sys.argv[2]
OUT = os.path.join(REPO, 'web/materiale/bac')
os.makedirs(OUT, exist_ok=True)

def pick(folder, kind):
    fs = [f for f in glob.glob(os.path.join(S, folder, '*.pdf')) + glob.glob(os.path.join(S, folder)) if os.path.isfile(f)]
    fs = [f for f in fs if not re.search(r'_L(SR|MA|GE)\b', f)]
    rx = r'_C_(var|Test)' if kind == 'subiect' else r'_(bar|Bar)'
    fs = [f for f in fs if re.search(rx, os.path.basename(f))]
    assert len(fs) == 1, (folder, kind, fs)
    return fs[0]

papers = []  # (year, order, slug, label, sursa, subj, barem)
def add(year, order, slug, label, sursa, subj, bar):
    papers.append(dict(year=year, order=order, slug=slug, label=label, sursa=sursa, s=subj, b=bar))

ST = 'st/'
def z(year, order, slug, label, sursa, folder):
    add(year, order, slug, label, sursa, pick(ST + folder, 'subiect'), pick(ST + folder, 'barem'))
def f(year, order, slug, label, sursa, subj, bar):
    add(year, order, slug, label, sursa, os.path.join(S, subj), os.path.join(S, bar))

MODEL, SIM, SIM2, SPEC, IUN, REZ, AUG = 10, 20, 21, 40, 50, 51, 60
L = {'model': 'Model', 'sim': 'Simulare clasa a XII-a', 'spec': 'Sesiunea specială', 'iun': 'Sesiunea iunie–iulie',
     'rez': 'Sesiunea iunie–iulie (rezervă)', 'aug': 'Sesiunea august'}

z(2019, MODEL, 'model', L['model'], 'Model', '2019_bacalaureat_modeledesubiecte_probescrise_Bac_2019_E_d_Informatica_modele')
z(2019, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2019_simulare_simulare_bac_XII_E_d_XII_scris_2019_simulare_variante_si_bareme')
z(2019, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2019_bacalaureat_Subiecte_si_bareme_speciala_E_d_scris_Sesiune_speciala_2019')
z(2019, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2019_bacalaureat_Subiecte_si_bareme_iunie_E_d_scris_04072019')
z(2019, REZ, 'iunie-rezerva', L['rez'], 'Sesiunea iunie–iulie (rezervă)', '2019_bacalaureat_Subiecte_si_bareme_iunie_E_d_scris_rezerva_04072019')

pb = 'pb/'
f(2020, MODEL, 'model', L['model'], 'Model', pb + 'E_d_Informatica_2020_sp_MI_C_var_model_LRO.pdf', pb + 'E_d_Informatica_2020_sp_MI_bar_model_LRO.pdf')
for n in range(1, 21):
    bar = f'r20/E_d_Informatica_2020_sp_MI_bar_test_{n:02d}.pdf'
    if not os.path.exists(os.path.join(S, bar)): bar = f'r20/E_d_Informatica_2020_sp_MI_bar_{n:02d}.pdf'
    f(2020, 30 + n / 100, f'test-{n:02d}', f'Test de antrenament {n}', f'Test de antrenament {n}', f'r20/E_d_Informatica_2020_sp_MI_C_var_test_{n:02d}.pdf', bar)
f(2020, SPEC, 'speciala', L['spec'], 'Sesiunea specială', pb + 'E_d_Informatica_2020_sp_MI_C_var_02_LRO.pdf', pb + 'E_d_Informatica_2020_sp_MI_bar_02_LRO.pdf')
f(2020, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', pb + 'E_d_Informatica_2020_sp_MI_C_var_06_LRO.pdf', pb + 'E_d_Informatica_2020_sp_MI_bar_06.pdf')
f(2020, AUG, 'august', L['aug'], 'Sesiunea august', pb + 'E_d_Informatica_2020_sp_MI_C_var_05_LRO.pdf', pb + 'E_d_Informatica_2020_sp_MI_bar_05.pdf')

z(2021, MODEL, 'model', L['model'], 'Model', '2021_bacalaureat_modeledesubiecte_probescrise_Bac_2021_E_d_Informatica_modele')
for d in sorted(glob.glob(os.path.join(S, ST, 'T*_bac_Bac_2021_Teste*'))):
    subj = pick(ST + os.path.basename(d), 'subiect')
    n = int(re.search(r'Test_(\d+)', subj).group(1))
    bd = [b for b in glob.glob(os.path.join(S, ST, 'T*_bareme_*Bac_2021_Bareme*', f'*_Bar_{n:02d}.pdf'))]
    assert len(bd) == 1, (n, bd)
    add(2021, 30 + n / 100, f'test-{n:02d}', f'Test de antrenament {n}', f'Test de antrenament {n}', subj, bd[0])
z(2021, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2021_simulare_simulare_bac_XII_E_d_2021_simulare_24032021')
z(2021, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2021_bacalaureat_Subiecte_si_bareme_iunie-iulie_E_d_30_iunie_2021')
z(2021, AUG, 'august', L['aug'], 'Sesiunea august', '2021_bacalaureat_Subiecte_si_bareme_august-septembrie_E_d_sesiune_august_2021')

z(2022, MODEL, 'model', L['model'], 'Model', '2022_bacalaureat_modeledesubiecte_probescrise_Bac_2022_E_d_Informatica_modele')
z(2022, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2022_simulare_simulare_bac_XII_Ed_2022_Simulare')
z(2022, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2022_bacalaureat_Subiecte_si_bareme_Ed_mai_2022_sesiune_speciala')
z(2022, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2022_bacalaureat_Subiecte_si_bareme_Ed_2022_22_iunie')
f(2022, AUG, 'august', L['aug'], 'Sesiunea august', pb + 'E_d_informatica_2022_sp_MI_C_var_05_LRO.pdf', pb + 'E_d_Informatica_2022_sp_MI_bar_05_LRO.pdf')

z(2023, MODEL, 'model', L['model'], 'Model', '2023_bacalaureat_modeledesubiecte_probescrise_Bac_2023_E_d_Informatica_modele')
z(2023, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2023_simulare_simulare_bac_XII_Ed_2023_simulare')
z(2023, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2023_bacalaureat_Subiecte_si_bareme_E_d_2023_ses_speciala')
z(2023, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2023_bacalaureat_Subiecte_si_bareme_E_d__2023_ses_iunie_iulie')
f(2023, AUG, 'august', L['aug'], 'Sesiunea august', pb + 'E_d_Informatica_2023_sp_MI_C_var_07_LRO.pdf', pb + 'E_d_Informatica_2023_sp_MI_bar_07_LRO.pdf')

z(2024, MODEL, 'model', L['model'], 'Model', '2024_bacalaureat_modeledesubiecte_probescrise_Bac_2024_E_d_Informatica_modele')
z(2024, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2024_simulare_simulare_bac_XII_E_d_2024_simulare')
z(2024, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2024_bacalaureat_Subiecte_si_bareme_E_d_2024_ses_speciala')
z(2024, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2024_bacalaureat_Subiecte_si_bareme_E_d_04_iulie_2024')
z(2024, AUG, 'august', L['aug'], 'Sesiunea august', '2024_E_d_21-aug-2024')

z(2025, MODEL, 'model', L['model'], 'Model', '2025_bacalaureat_modeledesubiecte_probescrise_Bac_2025_E_d_Informatica_modele')
z(2025, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2025_simulare_simulare_bac_XII_E_d_2025_simulare')
z(2025, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2025_E_d_2025_ses_speciala')
z(2025, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2025_E_d_2025_ses_iunie')
z(2025, REZ, 'iunie-rezerva', L['rez'], 'Sesiunea iunie–iulie (rezervă)', '2025_E_d_2025_ses_iunie_REZERVA')
z(2025, AUG, 'august', L['aug'], 'Sesiunea august', '2025_E_d_2025_sesiune_august')

z(2026, MODEL, 'model', L['model'], 'Model', '2026_bacalaureat_modeledesubiecte_probescrise_Bac_2026_E_d_Informatica_modele')
z(2026, SIM, 'simulare', L['sim'], 'Simulare clasa a XII-a', '2026_simulare_simulare_bac_XII_E_d_2026_Simulare')
z(2026, SIM2, 'simulare-2', 'Simulare clasa a XII-a (a doua)', 'Simulare clasa a XII-a (a doua)', '2026_Ed_2026_simulare_II')
z(2026, SPEC, 'speciala', L['spec'], 'Sesiunea specială', '2026_Ed_2026_ses_speciala')
z(2026, IUN, 'iunie', L['iun'], 'Sesiunea iunie–iulie', '2026_Ed_2026_ses_iunie-iulie')
z(2026, REZ, 'iunie-rezerva', L['rez'], 'Sesiunea iunie–iulie (rezervă)', '2026_Ed_2026_ses_iunie-iulie_Rezerva')
z(2026, AUG, 'august', L['aug'], 'Sesiunea august', '2026_Bac_E_d_sesiune_august_2026')

z(2027, MODEL, 'model', L['model'], 'Model', '2027_model')

out = []
for p in sorted(papers, key=lambda p: (-p['year'], p['order'])):
    base = f"{p['year']}-{p['slug']}"
    for k, suf in (('s', 'subiect'), ('b', 'barem')):
        src = p[k]
        assert open(src, 'rb').read(5) == b'%PDF-', src
        shutil.copyfile(src, os.path.join(OUT, f'{base}-{suf}.pdf'))
    out.append({'an': p['year'], 'nume': p['label'], 'sursa': f"BAC {p['year']} · {p['sursa']}",
                'subiect': f'/materiale/bac/{base}-subiect.pdf', 'barem': f'/materiale/bac/{base}-barem.pdf'})
json.dump(out, open(os.path.join(REPO, 'assets/data/bac_papers.json'), 'w'), ensure_ascii=False, indent=1)
print(len(out), 'papers')
