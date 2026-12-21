"""The 100 Sudan doodles that make up the posts-feed wallpaper.

Each entry is drawn as line art in a 100 x 100 box. The drawing only uses
strokes (the generator sets colour, width and caps), except where an
element carries class="f", which is filled with the stroke colour, for
dots, dates and small seeds.

People are not drawn as portraits: at doodle size a face cannot be
recognised, so each person appears as the object they are best known for
(Wardi's tanbour, Tayeb Salih's novel, Amanirenas's bow, ...). The catalog
in docs/sudan-doodle-wallpaper.md lists what each doodle stands for.

Fields: (key, English name, Arabic name, category, region, svg)
"""

PLACES = "Places & buildings"
PEOPLE = "People"
CUSTOMS = "Customs & traditions"
NATURE = "Food, crafts & nature"
EVENTS = "Events"
MEMORY = "In memory · لن ننسى"

# Arabic text inside a doodle: filled, in the bundled Noto Kufi Arabic.
AR = 'class="f ar" text-anchor="middle" direction="rtl"'


def beads(cx, cy, rx, ry, n, r=3.4):
    """A loop of n beads on an ellipse, for the sibha."""
    import math
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n - math.pi / 2
        out.append(f'<circle cx="{cx + rx * math.cos(a):.1f}" cy="{cy + ry * math.sin(a):.1f}" r="{r}"/>')
    return "".join(out)


DOODLES = [
    # ------------------------------------------------------------------
    # Places & buildings
    # ------------------------------------------------------------------
    ("meroe_pyramids", "Meroe pyramids (Bajrawiya)", "أهرامات البجراوية", PLACES, "River Nile State",
     '<path d="M6 85H94M10 85L24 40H28L42 85M34 85L50 22H54L70 85M62 85L76 45H79L92 85M43 50H61M40 64H64"/>'
     '<path d="M46 85V74H58V85"/>'),
    ("jebel_barkal", "Jebel Barkal & the Temple of Amun", "جبل البركل ومعبد آمون", PLACES, "Karima, Northern State",
     '<path d="M4 82H96M6 82L16 46L64 44L70 52L72 34Q74.5 26 77 34L78 54L86 60L94 82"/>'
     '<path d="M28 82V72M35 82V72M42 82V72M26 72H44"/><circle cx="26" cy="24" r="6"/>'),
    ("nuri", "Nuri pyramids", "أهرامات نوري", PLACES, "Northern State",
     '<path d="M4 84H96M10 84L44 28L78 84M70 84L81 64L92 84M27 56H61M19 70H69"/>'
     '<circle cx="80" cy="24" r="7"/><path d="M80 10V13M92 24H95M88.5 15.5L90.5 13.5M69 15L71.5 17.5"/>'),
    ("deffufa", "Western Deffufa of Kerma", "الدفوفة الغربية بكرمة", PLACES, "Kerma, Northern State",
     '<path d="M6 84H94M14 84V40H58V30H86V84"/>'
     '<path d="M22 84V78H28V72H34V66H40V60H46V54"/><path d="M66 84V70Q71 64 76 70V84"/>'
     '<path d="M20 48H28M34 48H42M64 38H72M74 50H80"/>'),
    ("naqa_lion_temple", "Lion Temple of Apedemak, Naqa", "معبد الأسد (أبادماك) بالنقعة", PLACES, "Naqa, River Nile State",
     '<path d="M6 86H94M10 86L18 24H44V86M56 86V24H82L90 86M44 34H56M16 30H46M54 30H84"/>'
     '<circle cx="31" cy="54" r="9" stroke-dasharray="3 3"/><circle cx="31" cy="54" r="5"/>'
     '<circle cx="69" cy="54" r="9" stroke-dasharray="3 3"/><circle cx="69" cy="54" r="5"/>'
     '<circle class="f" cx="29.5" cy="53" r="1"/><circle class="f" cx="32.5" cy="53" r="1"/>'
     '<circle class="f" cx="67.5" cy="53" r="1"/><circle class="f" cx="70.5" cy="53" r="1"/>'),
    ("naqa_kiosk", "The Kiosk at Naqa", "الكشك الروماني بالنقعة", PLACES, "Naqa, River Nile State",
     '<path d="M6 88H94M14 88V36H86V88M10 36H90"/>'
     '<path d="M38 36V31Q40 27 42 31V36M46 36V31Q48 27 50 31V36M54 36V31Q56 27 58 31V36M62 36V31Q64 27 66 31V36"/>'
     '<path d="M40 88V48H60V88M20 88V58M28 88V58M72 88V58M80 88V58"/>'
     '<path d="M19 58Q19 48 24 46Q29 48 29 58ZM71 58Q71 48 76 46Q81 48 81 58Z"/>'
     '<path d="M32 76V66Q35 61 38 66V76M62 76V66Q65 61 68 66V76"/>'),
    ("musawwarat_elephant", "Elephant reliefs of Musawwarat es-Sufra", "فيلة المصورات الصفراء", PLACES, "Butana, River Nile State",
     '<path d="M24 80V64Q20 42 44 42H58Q78 36 80 54Q82 66 76 72Q74 80 80 86"/>'
     '<path d="M62 48Q56 60 66 64Q72 58 68 48M28 72V86M36 72V86M54 72V86M64 70V86M28 72Q44 76 66 70"/>'
     '<path d="M23 52Q16 58 18 64M74 68Q70 74 65 72"/><circle class="f" cx="73" cy="52" r="1.6"/>'),
    ("soleb_temple", "Soleb temple columns", "أعمدة معبد صلب", PLACES, "Northern State",
     '<path d="M6 86H94M20 86V40H28V86M42 86V36H50V86M64 86V40H72V86"/>'
     '<path d="M17 40Q24 30 31 40M39 36Q46 26 53 36M61 40Q68 30 75 40M38 26H76V20H38Z"/>'
     '<path d="M82 86L88 76L92 86"/>'),
    ("old_dongola", "Old Dongola throne hall", "قصر العرش بدنقلا العجوز", PLACES, "Northern State",
     '<path d="M4 88Q50 72 96 88M30 80V34H70V80M30 56H70"/>'
     '<path d="M38 50V44A3 3 0 0 1 44 44V50M47 50V44A3 3 0 0 1 53 44V50M56 50V44A3 3 0 0 1 62 44V50"/>'
     '<path d="M44 80V68H56V80M30 34V28H36V34M42 34V28H48V34M54 34V28H60V34M66 34V28H70"/><path d="M18 84L28 72"/>'),
    ("faras_mural", "Faras cathedral murals", "جداريات كاتدرائية فرس", PLACES, "Nubia",
     '<rect x="22" y="12" width="56" height="76" rx="3"/><circle cx="50" cy="36" r="14"/>'
     '<ellipse cx="50" cy="38" rx="7.5" ry="9.5"/><circle class="f" cx="47" cy="36" r="1.6"/>'
     '<circle class="f" cx="53" cy="36" r="1.6"/><path d="M33 88Q35 60 50 54Q65 60 67 88M50 64V76M45 69H55"/>'),
    ("suakin", "Coral-stone houses of Suakin", "بيوت سواكن المرجانية", PLACES, "Red Sea State",
     '<path d="M18 84V28H54V84M54 40H82V84"/><rect x="24" y="38" width="16" height="14"/>'
     '<path d="M28 38V52M32 38V52M36 38V52M24 45H40M46 36V42M46 62V70M62 50V56M74 50V56M64 84V70H72V84M28 84V70H36V84"/>'
     '<path d="M6 92Q12 88 18 92T30 92T42 92T54 92T66 92T78 92T90 92"/>'),
    ("sennar_dam", "Sennar Dam", "خزان سنار", PLACES, "Sennar State",
     '<path d="M6 38H94V50H6ZM12 50V72M24 50V72M36 50V72M48 50V72M60 50V72M72 50V72M84 50V72"/>'
     '<path d="M12 62Q18 56 24 62M24 62Q30 56 36 62M36 62Q42 56 48 62M48 62Q54 56 60 62M60 62Q66 56 72 62M72 62Q78 56 84 62"/>'
     '<path d="M6 80Q11 76 16 80T26 80T36 80T46 80T56 80T66 80T76 80T86 80T96 80M10 88Q15 84 20 88T30 88T40 88T50 88T60 88T70 88T80 88T90 88"/>'),
    ("ram_sphinx", "Ram of Amun", "كبش آمون", PLACES, "Jebel Barkal & Naqa",
     '<path d="M30 76Q24 52 40 42Q56 34 66 44L78 60Q80 66 74 68L62 66Q58 76 46 78"/>'
     '<path d="M46 46A10 10 0 1 1 44 64A6 6 0 1 1 46 54"/><circle class="f" cx="66" cy="52" r="1.6"/>'
     '<path d="M18 78H84V86H18Z"/>'),
    ("nubian_door", "Painted Nubian house gate", "بوابة البيت النوبي", PLACES, "Nubia, Northern State",
     '<path d="M8 88V30H92V88M36 88V54A14 14 0 0 1 64 54V88M50 40V88"/>'
     '<path d="M8 38L14 32L20 38L26 32L32 38L38 32L44 38L50 32L56 38L62 32L68 38L74 32L80 38L86 32L92 38"/>'
     '<circle cx="22" cy="58" r="6"/><circle class="f" cx="22" cy="58" r="1.6"/><circle cx="78" cy="58" r="6"/>'
     '<circle class="f" cx="78" cy="58" r="1.6"/><path d="M18 76L22 70L26 76M74 76L78 70L82 76"/>'),
    ("nubian_house", "Domed Nubian houses", "البيوت النوبية بالقباب", PLACES, "Nubia, Northern State",
     '<path d="M4 84H96M10 84V54H50V84M50 84V60H88V84M14 54Q30 36 46 54M54 60Q69 44 84 60"/>'
     '<path d="M24 84V72Q30 66 36 72V84M64 84V74H74V84M16 62L20 58L24 62L28 58L32 62L36 58L40 62L44 58"/>'
     '<circle cx="80" cy="70" r="3"/>'),
    ("sabaloka", "Sabaloka gorge, the Sixth Cataract", "شلال السبلوقة", PLACES, "North of Khartoum",
     '<path d="M4 50L18 30L28 40L38 26L48 52M52 52L64 28L74 38L84 24L96 50"/>'
     '<path d="M10 92Q30 70 44 52M90 92Q70 70 56 52"/><ellipse cx="44" cy="74" rx="5" ry="3"/>'
     '<ellipse cx="58" cy="66" rx="4" ry="2.5"/><path d="M34 84Q38 80 42 84M52 80Q56 76 60 80M46 62Q50 58 54 62M60 88Q64 84 68 88"/>'),
    ("jebel_marra", "Deriba crater lakes, Jebel Marra", "بحيرة دريبة بجبل مرة", PLACES, "Darfur",
     '<path d="M4 86L34 40Q50 34 66 40L96 86"/><ellipse cx="50" cy="42" rx="14" ry="4"/>'
     '<path d="M24 70L30 64L34 70M60 66L66 60L72 66M16 22Q16 14 24 14Q28 8 34 14Q42 14 40 22Z"/>'),
    ("taka_mountains", "Taka mountains & Toteel, Kassala", "جبال التاكا وتوتيل بكسلا", PLACES, "Kassala",
     '<path d="M4 86Q8 40 30 44Q36 22 54 26Q64 14 76 30Q94 36 96 86M4 86H96"/>'
     '<path d="M30 44Q34 60 32 70M54 26Q56 44 60 52M76 30Q74 46 80 60"/>'
     '<path d="M18 86Q20 74 24 72M24 72L16 68M24 72L20 64M24 72L28 66M24 72L32 70"/>'),
    ("sanganeb", "Sanganeb lighthouse", "فنار سنقنيب", PLACES, "Red Sea, off Port Sudan",
     '<path d="M42 84L46 34H58L62 84M44 34V26H60V34M42 26L52 18L62 26M44.5 50H59.5M43.5 66H60.5"/>'
     '<path d="M66 26L80 20M66 31L82 33M38 26L24 20M38 31L22 33"/>'
     '<path d="M6 88Q12 84 18 88T30 88T42 88T54 88T66 88T78 88T90 88"/>'),
    ("red_sea_reef", "Red Sea coral reef", "الشعاب المرجانية بالبحر الأحمر", PLACES, "Port Sudan",
     '<path d="M24 38Q40 24 56 38Q40 52 24 38ZM56 38L66 30V46Z"/><circle class="f" cx="32" cy="36" r="1.6"/>'
     '<path d="M40 31Q44 38 40 45"/><path d="M60 90V72M60 78L50 68V60M60 74L70 64V56M70 64L78 60M50 68L44 64M30 90V78L24 72M30 82L36 76"/>'
     '<circle cx="72" cy="20" r="2"/><circle cx="78" cy="12" r="1.5"/><circle cx="66" cy="12" r="1"/>'),
    ("sambuk", "Sambuk dhow on the Red Sea", "السنبوك في البحر الأحمر", PLACES, "Red Sea coast",
     '<path d="M10 66H90L80 78H22ZM46 66V14M46 14L74 58H40"/><path d="M80 66L88 58"/>'
     '<path d="M6 86Q12 82 18 86T30 86T42 86T54 86T66 86T78 86T90 86"/>'),
    ("mahdi_tomb", "Tomb of the Mahdi", "قبة المهدي", PLACES, "Omdurman",
     '<path d="M8 86H92M26 86V56H74V86M30 56Q30 26 50 14Q70 26 70 56M50 14V6"/>'
     '<path d="M36 86V72Q40 66 44 72V86M56 86V72Q60 66 64 72V86M20 86V62H26M74 62H80V86"/>'
     '<path d="M30 46H70"/>'),
    ("khalifa_house", "Khalifa House Museum", "بيت الخليفة", PLACES, "Omdurman",
     '<path d="M8 86H92M16 86V36H84V86M16 36V30H24V36M32 36V30H40V36M48 36V30H56V36M64 36V30H72V36M78 36V30H84"/>'
     '<path d="M42 86V68Q50 60 58 68V86M24 48H32V56H24ZM68 48H76V56H68ZM16 60H84"/>'),
    ("republican_palace", "Old Republican Palace", "القصر الجمهوري القديم", PLACES, "Khartoum",
     '<path d="M6 86H94M10 86V40H90V86M10 62H90M40 40L50 32L60 40M50 32V14M50 14H64V22H50"/>'
     '<path d="M18 86V68M28 86V68M38 86V68M62 86V68M72 86V68M82 86V68M46 86V72H54V86"/>'
     '<path d="M16 56V48Q19 44 22 48V56M30 56V48Q33 44 36 48V56M64 56V48Q67 44 70 48V56M78 56V48Q81 44 84 48V56"/>'),
    ("university_khartoum", "University of Khartoum (Gordon College)", "جامعة الخرطوم", PLACES, "Khartoum",
     '<path d="M4 86H96M42 86V22H58V86M42 22V16H46V22M50 22V16M54 22V16H58M8 86V46H42M58 46H92V86"/>'
     '<circle cx="50" cy="34" r="4"/><path d="M14 86V68A4 4 0 0 1 22 68V86M27 86V68A4 4 0 0 1 35 68V86M65 86V68A4 4 0 0 1 73 68V86M78 86V68A4 4 0 0 1 86 68V86"/>'
     '<path d="M46 86V60A4 4 0 0 1 54 60V86"/>'),
    ("nilein_mosque", "Al-Nilein Mosque", "مسجد النيلين", PLACES, "Omdurman, at the confluence",
     '<path d="M16 70Q20 30 50 26Q80 30 84 70ZM50 26V70M50 26Q34 40 30 70M50 26Q66 40 70 70M50 26Q24 36 20 60M50 26Q76 36 80 60"/>'
     '<path d="M10 70H90V78H10ZM88 70V24L90 14L92 24V70"/>'
     '<path d="M6 88Q12 84 18 88T30 88T42 88T54 88T66 88T78 88T90 88"/>'),
    ("hamed_al_nil", "Sheikh Hamed al-Nil dome", "قبة الشيخ حمد النيل", PLACES, "Omdurman",
     '<path d="M8 86H92M32 86V50H68V86M32 50Q34 28 50 24Q66 28 68 50M50 24V16"/>'
     '<path d="M50 10A4 4 0 1 0 54 16A3 3 0 1 1 50 10Z"/><path d="M44 86V72Q50 66 56 72V86"/>'
     '<path d="M16 86V30L28 35L16 40M84 86V34L72 39L84 44"/>'),
    ("mogran", "Al-Mogran, where the Blue and White Niles meet", "المقرن ملتقى النيلين", PLACES, "Khartoum",
     '<path d="M4 18Q36 26 56 44M4 32Q30 36 48 48M4 86Q36 78 56 60M4 72Q30 68 48 56M56 44Q72 50 96 48M56 60Q72 58 96 62"/>'
     '<path d="M16 26Q20 24 24 26M18 78Q22 76 26 78M70 54Q74 52 78 54M84 55Q88 53 92 55"/>'
     '<path d="M44 52Q40 46 34 46M44 52Q40 50 36 54M44 52Q46 46 50 44"/>'),
    ("tuti_island", "Tuti Island", "جزيرة توتي", PLACES, "Khartoum",
     '<ellipse cx="54" cy="64" rx="32" ry="11"/><path d="M40 64V52M56 62V46M70 64V54"/>'
     '<circle cx="40" cy="48" r="5"/><circle cx="56" cy="41" r="6"/><circle cx="70" cy="50" r="5"/>'
     '<path d="M4 46Q14 30 26 56M8 40V50M14 34V52M20 38V54"/>'
     '<path d="M8 84Q13 80 18 84T28 84T38 84T48 84T58 84T68 84T78 84T88 84"/>'),
    ("corinthia", "Burj al-Fateh (the Corinthia 'egg')", "برج الفاتح", PLACES, "Khartoum",
     '<path d="M36 82Q22 40 50 10Q78 40 64 82Z"/><path d="M33 64Q50 70 67 64M31 48Q50 54 69 48M35 32Q50 38 65 32"/>'
     '<path d="M26 82H74V88H26Z"/><path d="M6 94Q12 90 18 94M82 94Q88 90 94 94"/>'),
    ("blue_nile_bridge", "Blue Nile bridge (1909)", "كبري النيل الأزرق", PLACES, "Khartoum",
     '<path d="M4 60H96M16 40H84M8 60L16 40L24 60L32 40L40 60L48 40L56 60L64 40L72 60L80 40L88 60"/>'
     '<path d="M24 60V80M50 60V80M76 60V80"/>'
     '<path d="M6 88Q12 84 18 88T30 88T42 88T54 88T66 88T78 88T90 88"/>'),
    ("omdurman_souq", "Omdurman souq", "سوق أم درمان", PLACES, "Omdurman",
     '<path d="M8 30H92M8 30Q14 38 20 30Q26 38 32 30Q38 38 44 30Q50 38 56 30Q62 38 68 30Q74 38 80 30Q86 38 92 30"/>'
     '<path d="M10 30V86M90 30V86M10 62H90V70H10Z"/><circle cx="26" cy="56" r="6"/><circle cx="44" cy="55" r="7"/>'
     '<path d="M60 62V52H72V62M78 62L82 50L86 62M30 38V44M50 38V46M70 38V44"/>'),
    ("atbara_train", "Sudan Railways steam train, Atbara", "قطار السكة حديد بعطبرة", PLACES, "Atbara",
     '<path d="M20 66V44H64V66M64 66V32H86V66M18 66H88M26 44V30H34V44M70 38H80V48H70Z"/>'
     '<circle cx="30" cy="72" r="7"/><circle cx="50" cy="72" r="7"/><circle cx="76" cy="72" r="7"/>'
     '<path d="M4 84H96M10 84V88M24 84V88M38 84V88M52 84V88M66 84V88M80 84V88M20 66L12 76"/>'
     '<circle cx="32" cy="22" r="5"/><circle cx="42" cy="14" r="4"/>'),
    ("cinema", "Open-air cinemas of old Khartoum", "سينمات الخرطوم القديمة", PLACES, "Khartoum & Omdurman",
     '<circle cx="40" cy="42" r="24"/><circle cx="40" cy="42" r="4"/><circle cx="40" cy="28" r="5"/>'
     '<circle cx="53" cy="38" r="5"/><circle cx="48" cy="54" r="5"/><circle cx="32" cy="54" r="5"/>'
     '<circle cx="27" cy="38" r="5"/><path d="M58 60Q74 80 92 66M62 66Q76 84 92 74"/>'
     '<path d="M66 70V76M74 74V80M82 74V80"/>'),

    # ------------------------------------------------------------------
    # People, each shown through the object they are known for
    # ------------------------------------------------------------------
    ("taharqa", "Taharqa, Kushite pharaoh: the double-cobra crown", "ترهاقا", PEOPLE, "Kush (Napata)",
     '<path d="M26 76Q24 30 50 24Q76 30 74 76ZM25 64H75M74 64Q86 76 80 92M70 66Q76 80 70 92"/>'
     '<path d="M42 64Q36 52 44 46Q48 43 46 34M58 64Q52 52 60 46Q64 43 62 34"/>'
     '<ellipse cx="46" cy="33" rx="3" ry="4"/><ellipse cx="62" cy="33" rx="3" ry="4"/>'),
    ("piye", "Piye (Piankhi): his victory stela", "بعانخي", PEOPLE, "Kush (Napata)",
     '<path d="M28 88V32A22 22 0 0 1 72 32V88ZM22 88H78"/><circle cx="50" cy="26" r="4"/>'
     '<path d="M46 26Q38 22 32 28M54 26Q62 22 68 28"/>'
     '<path d="M36 44H64M36 54H64M36 64H64M36 74H64M40 44V40M48 54V50M58 44V40M44 64V60M56 74V70"/>'),
    ("amanirenas", "Kandake Amanirenas: the archer queen who fought Rome", "الكنداكة أماني ريناس", PEOPLE, "Meroe",
     '<path d="M30 12Q66 50 30 88M30 12V88M12 50H84M84 50L76 45M84 50L76 55"/>'
     '<path d="M12 50L7 45M12 50L7 55M18 50L13 45M18 50L13 55"/>'),
    ("mahdi", "Muhammad Ahmad al-Mahdi: the patched jibba", "الإمام المهدي", PEOPLE, "Aba Island & Omdurman",
     '<path d="M30 20L18 32L26 40L32 34V86H68V34L74 40L82 32L70 20Q60 26 50 26Q40 26 30 20Z"/>'
     '<path d="M42 22Q50 34 58 22"/><rect x="38" y="44" width="10" height="9"/><rect x="54" y="58" width="9" height="10"/>'
     '<rect x="40" y="70" width="8" height="8"/><path d="M50 26V40"/>'),
    ("ali_dinar", "Sultan Ali Dinar: the wells of Abyar Ali", "السلطان علي دينار", PEOPLE, "Darfur",
     '<ellipse cx="50" cy="64" rx="22" ry="7"/><path d="M28 64V80Q50 90 72 80V64M32 64V24M68 64V24M28 24H72"/>'
     '<circle cx="50" cy="28" r="4"/><path d="M50 32V46M44 46H56L54 56H46Z"/><path d="M34 76H42M58 78H66M46 82H54"/>'),
    ("mehira", "Mehira bint Abboud: the war horse", "مهيرة بت عبود", PEOPLE, "Shaigiya land, Northern State",
     '<path d="M30 88Q28 60 40 44Q46 34 54 26L56 16L62 24Q74 26 82 40Q86 46 80 50Q74 52 70 48Q62 52 60 62Q60 76 66 88"/>'
     '<path d="M40 44L34 42L38 36L32 34L36 28L42 30"/><circle class="f" cx="66" cy="32" r="1.6"/>'
     '<path d="M58 30L72 46M64 26L60 40"/><path d="M60 40V48M56 38V45"/>'),
    ("osman_digna", "Osman Digna: the Beja sword and shield", "عثمان دقنة", PEOPLE, "Eastern Sudan",
     '<circle cx="38" cy="54" r="22"/><circle cx="38" cy="54" r="15"/><circle cx="38" cy="54" r="4"/>'
     '<path d="M58 22L84 84M62 21L88 83M52 26L68 18M57 18L60 21"/>'),
    ("ali_abdel_latif", "Ali Abdel Latif: the White Flag of 1924", "علي عبد اللطيف واللواء الأبيض", PEOPLE, "Khartoum",
     '<path d="M24 90V10M24 14H82L74 32L82 50H24"/><path d="M40 20Q50 28 46 34Q42 40 52 46"/>'
     '<path d="M64 26A6 6 0 1 0 70 34A4.5 4.5 0 1 1 64 26Z"/><path d="M16 90H32"/>'),
    ("azhari", "Ismail al-Azhari: raising the flag on 1 January 1956", "إسماعيل الأزهري ورفع علم الاستقلال", PEOPLE, "Khartoum",
     '<path d="M26 90V12M16 90H36M26 16Q42 10 56 16Q70 22 86 16V50Q70 56 56 50Q42 44 26 50"/>'
     '<path d="M26 27Q42 21 56 27Q70 33 86 27M26 38Q42 32 56 38Q70 44 86 38"/>'
     '<text x="58" y="76" font-size="15" font-family="sans-serif" stroke="none" class="f">1956</text>'),
    ("babikr_bedri", "Babikr Bedri: pioneer of girls' schooling", "بابكر بدري", PEOPLE, "Rufaa & Omdurman",
     '<path d="M36 66Q36 40 50 36Q64 40 64 66ZM30 66H70M48 36V26H52V36"/><circle cx="50" cy="23" r="3"/>'
     '<circle cx="50" cy="72" r="4"/><path d="M14 84L30 78L46 84V90L30 84L14 90Z"/>'),
    ("wardi", "Mohammed Wardi: the Nubian tanbour", "محمد وردي", PEOPLE, "Sawarda, Nubia",
     '<path d="M30 80Q30 62 50 62Q70 62 70 80Q50 90 30 80ZM34 66L24 18M66 66L76 18M18 22L82 14"/>'
     '<path d="M42 82L40 20M50 84V18M58 82L60 18"/><path d="M84 40Q90 42 88 48M84 40V52"/><circle class="f" cx="82" cy="52" r="2.4"/>'),
    ("hamza_el_din", "Hamza El Din: the oud", "حمزة علاء الدين", PEOPLE, "Nubia",
     '<path d="M30 86Q14 60 34 42Q50 30 60 40Q76 54 58 80Q46 92 30 86Z"/><circle cx="44" cy="62" r="6"/>'
     '<path d="M58 42L82 16L90 20M40 76L78 22M44 78L82 24"/><path d="M34 78L46 82"/>'),
    ("tayeb_salih", "Tayeb Salih: 'Season of Migration to the North'", "الطيب صالح", PEOPLE, "Karmakol, Northern State",
     '<path d="M10 76Q30 68 50 76Q70 68 90 76V46Q70 38 50 46Q30 38 10 46ZM50 46V76"/>'
     '<path d="M16 54Q26 50 42 54M16 62Q26 58 42 62M16 70Q26 66 36 70"/><path d="M70 70V56M70 56Q64 52 60 56M70 56Q76 52 80 56M70 56Q66 50 64 48M70 56Q74 50 76 48"/>'
     '<path d="M24 26L30 30L36 26M44 18L50 22L56 18M62 28L68 32L74 28"/>'),
    ("el_salahi", "Ibrahim El-Salahi: the painter's palette", "إبراهيم الصلحي", PEOPLE, "Omdurman",
     '<path d="M20 50Q18 24 50 22Q82 22 84 46Q86 60 70 60Q60 60 62 70Q64 82 46 82Q22 80 20 50Z"/>'
     '<circle cx="38" cy="64" r="5"/><circle cx="36" cy="38" r="4"/><circle cx="52" cy="32" r="4"/><circle cx="68" cy="38" r="4"/>'
     '<circle cx="30" cy="50" r="3"/><path d="M60 72L86 94M58 70L62 74"/>'),
    ("shibrain", "Ahmed Shibrain: the calligrapher's reed pen", "أحمد شبرين", PEOPLE, "Khartoum School",
     '<path d="M24 82V68Q24 58 34 58H46Q56 58 56 68V82ZM32 58V52H48V58"/>'
     '<path d="M54 50L82 14M58 54L86 18M82 14L86 18M54 50L50 58L58 54"/>'
     '<path d="M60 86Q74 62 88 74"/><circle class="f" cx="76" cy="88" r="2"/>'),
    ("kamala_ishaq", "Kamala Ibrahim Ishaq: the Crystalist crystal", "كمالا إبراهيم إسحق", PEOPLE, "Khartoum",
     '<path d="M50 10L80 28V66L50 88L20 66V28ZM50 10V46M20 28L50 46L80 28M50 46V88"/>'
     '<circle class="f" cx="33" cy="48" r="1.6"/><circle class="f" cx="40" cy="51" r="1.6"/><path d="M33 60Q37 64 41 62"/>'),
    ("khalil_farah", "Khalil Farah: the gramophone", "خليل فرح", PEOPLE, "Nubia & Omdurman",
     '<path d="M14 64H54V84H14ZM12 64H56"/><ellipse cx="34" cy="62" rx="16" ry="3"/>'
     '<ellipse cx="72" cy="30" rx="15" ry="6" transform="rotate(47 72 30)"/>'
     '<path d="M40 56L61.8 19M44 60L82.2 41M40 56Q41 59 44 60M34 62L42 58"/>'),
    ("aisha_falatiya", "Aisha al-Falatiya: the radio", "عائشة الفلاتية", PEOPLE, "Omdurman",
     '<rect x="16" y="36" width="68" height="44" rx="8"/><circle cx="38" cy="58" r="12"/>'
     '<path d="M30 52H46M28 58H48M30 64H46M60 36L74 14M30 80V86M70 80V86"/>'
     '<circle cx="66" cy="50" r="5"/><circle cx="66" cy="66" r="5"/>'
     '<path d="M84 24V14L92 12V22"/><circle class="f" cx="82" cy="24" r="2.4"/><circle class="f" cx="90" cy="22" r="2.4"/>'),
    ("hawa_tagtaga", "Hawa al-Tagtaga: the daluka drum", "حواء الطقطاقة", PEOPLE, "Kordofan & Omdurman",
     '<ellipse cx="50" cy="22" rx="18" ry="5"/><path d="M32 22Q30 46 44 54L42 82Q50 88 58 82L56 54Q70 46 68 22"/>'
     '<path d="M34 30L40 40L46 30L52 40L58 30L64 40M44 54H56"/><path d="M80 30V18L88 16V28"/>'
     '<circle class="f" cx="78" cy="30" r="2.4"/><circle class="f" cx="86" cy="28" r="2.4"/>'),
    ("kabli", "Abdel Karim al-Kabli: the vintage microphone", "عبد الكريم الكابلي", PEOPLE, "Port Sudan & Khartoum",
     '<rect x="38" y="14" width="24" height="32" rx="7"/><path d="M38 24H62M38 30H62M38 36H62"/>'
     '<path d="M30 30Q30 52 50 52Q70 52 70 30M50 52V84M36 86H64"/>'),
    ("mostafa_sid_ahmed", "Mostafa Sid Ahmed: the cassette tape", "مصطفى سيد أحمد", PEOPLE, "Gezira",
     '<rect x="14" y="28" width="72" height="46" rx="4"/><rect x="22" y="34" width="56" height="22" rx="3"/>'
     '<circle cx="36" cy="45" r="5"/><circle cx="64" cy="45" r="5"/><path d="M41 45H59M28 74L32 64H68L72 74"/>'),
    ("mahjoub_sharif", "Mahjoub Sharif: the dove of his poems", "محجوب شريف", PEOPLE, "Omdurman",
     '<path d="M18 58Q30 44 50 46L70 32Q76 30 78 36L74 46Q86 54 82 60Q70 70 46 68Q30 68 18 58Z"/>'
     '<path d="M40 52Q50 32 64 28"/><circle class="f" cx="72" cy="38" r="1.4"/>'
     '<path d="M78 36L88 34M84 34Q88 28 92 30M86 34Q90 38 94 36"/>'),
    ("fayturi", "Muhammad al-Fayturi: poet of Africa", "محمد الفيتوري", PEOPLE, "Africa-wide",
     '<path d="M36 12L56 10L64 16L72 20L80 32L90 34L84 46L76 56L74 70L64 84L56 88L52 78L48 64L44 56L36 50L22 46L12 38L14 26L24 16Z"/>'
     '<path d="M66 36L68 31L70 36L75 36L71 39L72 44L68 41L64 44L65 39L61 36Z"/>'),
    ("fatima_ahmed_ibrahim", "Fatima Ahmed Ibrahim: first woman MP (1965)", "فاطمة أحمد إبراهيم", PEOPLE, "Omdurman",
     '<path d="M20 48H80V88H20ZM16 48H84M40 48V44H60V48"/><path d="M42 14H60V44H42Z"/><path d="M46 28L50 33L57 22"/>'),
    ("ismail_ahmed_ismail", "Ismail Ahmed Ismail: Sudan's first Olympic medal (2008)", "إسماعيل أحمد إسماعيل", PEOPLE, "Khartoum",
     '<path d="M36 10L50 46L64 10M44 10L50 26L56 10"/><circle cx="50" cy="64" r="18"/><circle cx="50" cy="64" r="12"/>'
     '<text x="41" y="69" font-size="11" font-family="sans-serif" stroke="none" class="f">800</text>'),
    ("hilal_merrikh", "Al-Hilal and Al-Merrikh, the Omdurman derby", "الهلال والمريخ", PEOPLE, "Omdurman",
     '<circle cx="50" cy="58" r="26"/><path d="M50 48L59 54L56 64H44L41 54ZM50 48V32M59 54L74 50M56 64L64 78M44 64L36 78M41 54L26 50"/>'
     '<path d="M14 10A9 9 0 1 0 24 24A7 7 0 1 1 14 10Z"/>'
     '<path d="M84 8L86.5 14L93 14L88 18L90 24L84 20.5L78 24L80 18L75 14L81.5 14Z"/>'),

    # ------------------------------------------------------------------
    # Customs & traditions
    # ------------------------------------------------------------------
    ("jirtig", "Jirtig wedding ritual: the bowl of milk and the gold crescent", "الجرتق", CUSTOMS, "All of Sudan",
     '<path d="M22 60H78Q76 82 50 84Q24 82 22 60ZM28 64Q38 60 50 64Q62 68 72 64"/>'
     '<path d="M44 14A12 12 0 1 0 58 32A9 9 0 1 1 44 14Z"/><path d="M14 46Q50 30 86 46"/>'
     '<circle cx="24" cy="42" r="2.4"/><circle cx="36" cy="38" r="2.4"/><circle cx="64" cy="38" r="2.4"/><circle cx="76" cy="42" r="2.4"/>'),
    ("henna", "Henna night", "ليلة الحنة", CUSTOMS, "All of Sudan",
     '<path d="M38 90V62L30 46Q28 40 33 40L40 50V22Q40 17 44 17Q48 17 48 22V46V18Q48 13 52 13Q56 13 56 18V46V22Q56 18 60 18Q64 18 64 22V48V30Q64 26 67.5 26Q71 26 71 30V62Q71 76 62 82V90"/>'
     '<circle cx="55" cy="64" r="5"/><path d="M55 54V58M55 70V74M45 64H49M61 64H65M44 30H44.1M52 26H52.1M60 32H60.1"/>'
     '<path d="M38 84Q44 80 50 84Q56 88 62 84"/>'),
    ("bakhoor", "Bakhoor: the incense burner", "المبخر والبخور", CUSTOMS, "All of Sudan",
     '<path d="M32 46H68Q66 60 50 62Q34 60 32 46ZM44 62L42 76H58L56 62M34 86Q36 76 50 76Q64 76 66 86Z"/>'
     '<path d="M44 40Q38 32 46 26Q54 20 48 12M56 40Q62 32 56 24"/>'),
    ("jabana", "Jabana coffee", "الجبنة", CUSTOMS, "All of Sudan, especially the East",
     '<circle cx="44" cy="64" r="20"/><path d="M38 46L40 26H48L50 46M60 56Q74 48 80 34M40 30Q24 32 26 56"/>'
     '<path d="M42 26L40 16M44 26V14M46 26L48 16M72 74H86Q86 84 79 84Q72 84 72 74Z"/>'),
    ("sitt_al_shai", "Sitt al-shai: the street tea lady's kettle and stool", "ست الشاي", CUSTOMS, "Cities across Sudan",
     '<path d="M24 50Q24 36 40 36Q56 36 56 50V62Q56 70 40 70Q24 70 24 62ZM36 36Q36 30 40 30Q44 30 44 36"/>'
     '<path d="M56 52Q66 48 70 40M24 46Q16 48 18 58"/><path d="M56 90L62 76H84L90 90M62 76L90 90M84 76L56 90"/>'
     '<path d="M12 76H24L22 90H14Z"/>'),
    ("tobe", "The tobe", "التوب السوداني", CUSTOMS, "All of Sudan",
     '<path d="M50 12Q36 12 36 28L28 46Q22 70 26 90H74Q78 70 72 46L64 28Q64 12 50 12Z"/>'
     '<path d="M44 27Q44 36 50 36Q56 36 56 27Q56 20 50 20Q44 20 44 27"/><path d="M64 32Q44 52 28 54M70 50Q52 70 30 72"/>'
     '<circle class="f" cx="54" cy="62" r="1.4"/><circle class="f" cx="62" cy="70" r="1.4"/><circle class="f" cx="46" cy="80" r="1.4"/>'),
    ("jalabiya", "Jalabiya and imma", "الجلابية والعمة", CUSTOMS, "All of Sudan",
     '<circle cx="50" cy="24" r="8"/><path d="M40 22Q40 10 50 10Q60 10 60 22Q50 18 40 22Z"/>'
     '<path d="M38 36L28 88H72L62 36ZM50 36V50M38 38L24 62L32 64L40 48M62 38L76 62L68 64L60 48"/>'
     '<path d="M30 92H44M56 92H70"/>'),
    ("markoob", "The markoob leather shoe", "المركوب", CUSTOMS, "All of Sudan",
     '<path d="M12 70Q14 58 30 56Q40 54 50 48Q58 44 66 50Q78 58 90 62Q94 66 88 70ZM12 70H90"/>'
     '<path d="M30 60Q46 58 56 52" stroke-dasharray="2 3"/><path d="M48 50Q56 56 66 54"/>'),
    ("dhikr", "Friday Sufi dhikr", "الذكر الصوفي يوم الجمعة", CUSTOMS, "Omdurman & across Sudan",
     '<circle cx="50" cy="18" r="6"/><path d="M44 30L26 82Q50 92 74 82L56 30ZM44 32L30 18M56 32L72 20"/>'
     '<rect x="40" y="50" width="8" height="8"/><rect x="54" y="62" width="9" height="8"/><rect x="36" y="70" width="7" height="7"/>'
     '<path d="M18 60Q14 70 20 80M82 60Q86 70 80 80"/>'),
    ("nugara", "The nugara kettle drum", "النقارة", CUSTOMS, "Darfur, Kordofan & Sufi circles",
     '<ellipse cx="50" cy="38" rx="30" ry="8"/><path d="M20 38Q22 76 50 80Q78 76 80 38"/>'
     '<path d="M26 44L34 70M40 46L44 78M60 46L56 78M74 44L66 70"/><path d="M60 14L46 34M80 18L62 34"/>'),
    ("iftar_street", "Ramadan iftar on the street", "فطور الضرا في رمضان", CUSTOMS, "All of Sudan",
     '<path d="M8 76L22 58H92L78 76ZM20 66H86"/><ellipse cx="36" cy="64" rx="7" ry="3"/><ellipse cx="56" cy="64" rx="7" ry="3"/>'
     '<path d="M70 60V66H76V60"/><path d="M22 14A12 12 0 1 0 36 32A9 9 0 1 1 22 14Z"/><circle cx="62" cy="22" r="1.4"/><circle cx="78" cy="34" r="1.4"/>'),
    ("mawlid_doll", "Mawlid sugar doll", "عروسة المولد", CUSTOMS, "All of Sudan",
     '<circle cx="28" cy="26" r="5"/><path d="M23 20L25 13L28 18L31 13L33 20M28 32L10 82Q28 88 46 82Z"/>'
     '<path d="M28 32L22 84M28 32L28 86M28 32L34 84M26 40L17 47M30 40L39 47"/>'
     '<path d="M54 58Q54 52 60 52H82Q86 52 86 58V66H54ZM82 52L88 36L97 40L96 48L88 50M88 36L86 30M54 58Q47 60 49 70M58 66V84M66 66V84M74 66V84M83 66V84"/>'
     '<path d="M6 90H96"/>'),
    ("khalwa", "Khalwa: the wooden lawh slate", "الخلوة واللوح", CUSTOMS, "All of Sudan",
     '<path d="M44 18V8H56V18M30 18H70Q72 18 72 22V80Q72 88 50 88Q28 88 28 80V22Q28 18 30 18Z"/>'
     '<path d="M34 32Q38 28 42 32T50 32T58 32T66 32M34 44Q38 40 42 44T50 44T58 44T66 44M34 56Q38 52 42 56T50 56T58 56T66 56M34 68Q38 64 42 68T50 68T58 68"/>'),
    ("nuba_wrestling", "Nuba wrestling", "مصارعة النوبة", CUSTOMS, "Nuba Mountains, South Kordofan",
     '<circle cx="44" cy="22" r="6"/><circle cx="57" cy="22" r="6"/>'
     '<path d="M42 30L34 56M59 30L67 56M34 56L22 86M34 56L42 72L40 86M67 56L79 86M67 56L59 72L61 86"/>'
     '<path d="M41 34L60 40M60 34L41 40M30 50H38M63 50H71"/>'
     '<path d="M12 90H88M14 82Q10 78 14 74M86 82Q90 78 86 74"/>'),
    ("beja_comb", "Beja khilal comb", "خلال البجا", CUSTOMS, "Red Sea hills",
     '<path d="M30 20H70Q74 34 66 40H34Q26 34 30 20Z"/><path d="M50 24L56 30L50 36L44 30Z"/>'
     '<path d="M36 40V86M42 40V86M48 40V86M54 40V86M60 40V86M66 40V80"/>'),
    ("camel", "Camel caravans and the camel markets", "الجمل وسوق الإبل", CUSTOMS, "Kordofan, Darfur & Butana",
     '<path d="M20 56Q22 40 40 36Q50 26 58 38Q66 44 70 40L76 26Q78 20 84 22L90 26L84 30L80 30L76 48Q72 56 64 58Q40 62 20 56Z"/>'
     '<path d="M26 58L24 88M34 60L36 88M58 60L56 88M66 58L70 88M20 52Q14 58 16 66"/>'
     '<path d="M40 40L38 50M48 36L48 50M56 40L58 50M38 50H58"/>'),
    ("angareeb", "Angareeb, the rope bed", "العنقريب", CUSTOMS, "All of Sudan",
     '<path d="M10 48L28 36H90L72 48ZM10 48V78M72 48V78M90 36V66M28 36V42"/>'
     '<path d="M20 48L38 36M32 48L50 36M44 48L62 36M56 48L74 36M18 42H82"/>'
     '<circle cx="10" cy="62" r="2.4"/><circle cx="72" cy="62" r="2.4"/>'),
    ("tabaq", "Tabaq, the woven food cover", "الطبق", CUSTOMS, "Darfur & across Sudan",
     '<path d="M12 80Q50 92 88 80Q74 40 54 20H46Q26 40 12 80Z"/><path d="M46 20Q50 12 54 20"/>'
     '<path d="M22 62Q50 70 78 62M32 44Q50 50 68 44"/>'
     '<path d="M24 62L30 52L36 63L42 53L48 64L54 54L60 64L66 54L72 63L76 56"/>'),
    ("siniya", "Siniya, the shared tray", "الصينية", CUSTOMS, "All of Sudan",
     '<ellipse cx="50" cy="62" rx="40" ry="16"/><ellipse cx="50" cy="62" rx="34" ry="12"/>'
     '<ellipse cx="38" cy="58" rx="8" ry="4"/><ellipse cx="62" cy="58" rx="8" ry="4"/><ellipse cx="50" cy="68" rx="8" ry="4"/>'
     '<path d="M38 52V46M62 52V46M46 38Q50 34 54 38"/>'),
    ("zeer", "Zeer water jars and the sabeel", "الزير والسبيل", CUSTOMS, "All of Sudan",
     '<path d="M24 50L28 90M76 50L72 90M22 50H78M27 72H73"/>'
     '<path d="M42 14H58M42 14Q22 34 38 62Q50 70 62 62Q78 34 58 14"/>'
     '<path d="M84 26V40M80 40H88L86 48H82Z"/><path d="M44 76V80M56 78V82"/>'),
    ("saqiya", "The saqiya waterwheel", "الساقية", CUSTOMS, "Northern State",
     '<circle cx="40" cy="54" r="24"/><circle cx="40" cy="54" r="4"/><path d="M40 30V78M16 54H64M23 37L57 71M57 37L23 71"/>'
     '<path d="M36 26H44V32H36ZM60 50H66V58H60ZM36 76H44V82H36ZM14 50H20V58H14Z"/>'
     '<path d="M64 76H96M70 82Q74 78 78 82M84 82Q88 78 92 82"/>'),
    ("haboob", "The haboob dust storm", "الهبوب", CUSTOMS, "Khartoum & the north",
     '<path d="M6 82Q4 60 16 56Q14 40 30 40Q34 24 52 28Q64 16 78 30Q94 30 92 50Q98 62 92 82"/>'
     '<path d="M20 64Q26 56 34 62M40 48Q48 40 56 46M62 60Q70 52 78 58M30 76Q38 70 46 76"/>'
     '<path d="M4 90H40M52 90H96M58 12H70M66 6H76"/>'),
    ("mirwaha", "Woven palm-leaf fan", "المروحة السعف", CUSTOMS, "All of Sudan",
     '<path d="M50 54Q20 50 18 26Q30 10 50 10Q70 10 82 26Q80 50 50 54ZM50 54V90"/>'
     '<path d="M24 22H76M20 32H80M24 42H76M34 14L28 46M50 10V54M66 14L72 46"/>'),
    ("silver_bangles", "Nubian silver bangles", "الحجول والأساور الفضية", CUSTOMS, "Nubia & the north",
     '<ellipse cx="36" cy="50" rx="20" ry="12"/><ellipse cx="36" cy="50" rx="14" ry="8"/>'
     '<ellipse cx="64" cy="60" rx="20" ry="12"/><ellipse cx="64" cy="60" rx="14" ry="8"/>'
     '<circle class="f" cx="36" cy="38" r="3"/><circle class="f" cx="64" cy="72" r="3"/><circle cx="84" cy="22" r="4"/><circle cx="74" cy="16" r="3"/>'),
    ("raksha", "The raksha (tuk-tuk)", "الركشة", CUSTOMS, "Cities across Sudan",
     '<path d="M24 30H76Q84 30 84 40V70M24 30Q14 34 12 54V70M10 70H86"/>'
     '<path d="M24 30L30 52H50V30M50 52H84M60 40H74"/><circle cx="24" cy="76" r="7"/><circle cx="72" cy="76" r="7"/>'
     '<circle cx="12" cy="60" r="2"/>'),

    # ------------------------------------------------------------------
    # Food, crafts & nature
    # ------------------------------------------------------------------
    ("kisra", "Kisra and sorghum (dura)", "الكسرة والذرة", NATURE, "All of Sudan",
     '<path d="M50 92V40M50 72Q34 62 24 68M50 60Q66 50 76 56"/>'
     '<ellipse cx="50" cy="26" rx="9" ry="14"/><circle class="f" cx="46" cy="18" r="1.6"/><circle class="f" cx="54" cy="18" r="1.6"/>'
     '<circle class="f" cx="50" cy="24" r="1.6"/><circle class="f" cx="45" cy="30" r="1.6"/><circle class="f" cx="55" cy="30" r="1.6"/>'
     '<circle class="f" cx="50" cy="35" r="1.6"/>'),
    ("aseeda", "Aseeda with mullah", "العصيدة بالملاح", NATURE, "All of Sudan",
     '<path d="M20 56H80Q78 82 50 84Q22 82 20 56ZM30 56Q50 30 70 56M26 58Q50 66 74 58"/>'
     '<path d="M72 50L88 22M86 26Q92 20 88 16Q84 14 82 20"/>'),
    ("ful", "Ful in the gidra pot", "قدرة الفول", NATURE, "All of Sudan",
     '<path d="M30 34Q20 44 22 58Q26 76 50 76Q74 76 78 58Q80 44 70 34ZM38 34V26H62V34M36 24H64M48 24V18H52V24"/>'
     '<path d="M22 50H16M78 50H84M36 92Q40 86 36 82M50 92Q54 86 50 80M64 92Q68 86 64 82"/>'),
    ("karkade", "Karkade (hibiscus drink)", "الكركدي", NATURE, "Kordofan & Darfur",
     '<path d="M28 32L32 88H60L64 32ZM29 46H63M50 26L56 10H62"/><rect x="36" y="56" width="8" height="8"/><rect x="48" y="64" width="7" height="7"/>'
     '<circle cx="78" cy="24" r="3"/><circle cx="78" cy="14" r="5"/><circle cx="87" cy="21" r="5"/><circle cx="84" cy="31" r="5"/>'
     '<circle cx="72" cy="31" r="5"/><circle cx="69" cy="21" r="5"/>'),
    ("peanuts", "Ful Sudani (peanuts)", "الفول السوداني", NATURE, "Kordofan & Darfur",
     '<path d="M30 28Q20 28 22 40Q24 48 30 50Q36 52 38 60Q42 72 54 70Q66 68 62 54Q60 44 52 40Q46 38 44 30Q40 22 30 28Z"/>'
     '<path d="M30 36L34 34M48 52L52 50M44 62L48 60"/><path d="M68 70Q72 62 80 64Q86 66 84 74Q90 80 84 86Q76 90 72 82Q66 78 68 70Z"/>'),
    ("dates", "Date palms of the north", "نخيل الشمالية", NATURE, "Northern State",
     '<path d="M46 92Q44 62 50 36M54 92Q52 62 56 36"/>'
     '<path d="M53 34Q36 22 18 32M53 34Q40 16 30 10M53 34Q60 14 74 12M53 34Q68 24 86 34M53 34Q66 36 76 50M53 34Q38 36 28 50"/>'
     '<circle class="f" cx="46" cy="44" r="2.2"/><circle class="f" cx="42" cy="48" r="2.2"/><circle class="f" cx="47" cy="50" r="2.2"/>'
     '<circle class="f" cx="62" cy="44" r="2.2"/><circle class="f" cx="66" cy="48" r="2.2"/><circle class="f" cx="61" cy="50" r="2.2"/>'
     '<path d="M48 60H52M48 72H52M48 84H52"/>'),
    ("dom_palm", "Dom palm", "شجرة الدوم", NATURE, "Northern & Eastern Sudan",
     '<path d="M50 92V60L36 40M50 60L64 42"/>'
     '<path d="M36 40L22 32M36 40L26 24M36 40L36 20M36 40L46 24M64 42L54 26M64 42L64 22M64 42L74 26M64 42L80 34"/>'
     '<circle cx="40" cy="48" r="3"/><circle cx="60" cy="50" r="3"/>'),
    ("tabaldi", "Tabaldi (baobab) tree", "شجرة التبلدي", NATURE, "Kordofan & Darfur",
     '<path d="M38 88Q40 60 36 44L46 46L50 36L54 46L64 44Q60 60 62 88M30 88H70"/>'
     '<path d="M36 44L22 36L18 28M22 36L12 38M50 36L46 24M50 36L56 22M64 44L78 36L84 28M78 36L88 40"/>'
     '<path d="M18 28V36M88 40V48M56 22V30"/><ellipse cx="18" cy="38" rx="2" ry="3"/><ellipse cx="88" cy="50" rx="2" ry="3"/>'
     '<ellipse cx="56" cy="32" rx="2" ry="3"/><path d="M46 88V74Q50 70 54 74V88"/>'),
    ("gum_arabic", "Hashab acacia and gum arabic", "الهشاب والصمغ العربي", NATURE, "Kordofan, the gum belt",
     '<path d="M50 88V58M50 66L36 50M50 62L64 48M40 88H60"/>'
     '<path d="M18 46Q30 30 50 34Q72 30 84 46Q62 52 50 48Q34 52 18 46Z"/>'
     '<circle class="f" cx="48" cy="72" r="2"/><circle class="f" cx="53" cy="80" r="1.6"/><circle class="f" cx="42" cy="56" r="1.6"/>'),
    ("cotton", "Gezira cotton", "قطن الجزيرة", NATURE, "Gezira",
     '<path d="M48 92Q46 70 50 54M48 74Q60 66 66 56"/>'
     '<circle cx="50" cy="38" r="8"/><circle cx="41" cy="45" r="7"/><circle cx="59" cy="45" r="7"/><circle cx="50" cy="50" r="6"/>'
     '<path d="M40 54L50 60L60 54"/><circle cx="70" cy="48" r="5"/><circle cx="65" cy="44" r="4"/><circle cx="74" cy="43" r="4"/>'),
    ("secretary_bird", "Secretary bird, the national emblem", "صقر الجديان", NATURE, "National emblem",
     '<ellipse cx="44" cy="44" rx="18" ry="10" transform="rotate(-20 44 44)"/><circle cx="66" cy="26" r="6"/>'
     '<path d="M58 36L62 31M72 26L78 28L72 30M62 22L54 14M61 26L50 20M63 20L58 11M44 52L40 88M50 51L56 88"/>'
     '<path d="M34 88H46M50 88H62M28 50L10 62M30 52L14 68"/><circle class="f" cx="67" cy="25" r="1.2"/>'),
    ("gazelle", "Dinder National Park gazelle", "غزال حظيرة الدندر", NATURE, "Dinder, Sennar State",
     '<path d="M28 56Q30 44 50 46Q62 46 66 40L70 26L80 30L76 34L70 34L68 46Q66 58 54 60H34Q28 60 28 56Z"/>'
     '<path d="M71 25Q68 14 72 8M74 26Q74 14 80 10M32 60L30 86M38 60L40 86M56 60L54 86M62 58L66 86M28 54L22 50"/>'),
    ("nile_felucca", "Sailboats on the Nile", "المراكب الشراعية في النيل", NATURE, "The Nile",
     '<path d="M14 70Q50 84 86 70ZM50 72V16M52 14L82 62H52Z"/><path d="M48 22L26 60H48"/>'
     '<path d="M6 88Q12 84 18 88T30 88T42 88T54 88T66 88T78 88T90 88"/>'),
    ("kerma_beaker", "Kerma black-topped beaker", "فخار كرمة", NATURE, "Kerma, Northern State",
     '<path d="M30 14H70Q72 50 58 76Q54 86 50 86Q46 86 42 76Q28 50 30 14Z"/><path d="M30 30Q50 36 70 30"/>'
     '<path d="M34 46L40 42M44 50L50 46M54 50L60 46M38 60L44 56M54 60L60 56"/>'),
    ("baskets", "Woven palm baskets (gufa)", "القفة والسلال", NATURE, "All of Sudan",
     '<path d="M22 44H78L70 86H30ZM22 44Q50 20 78 44"/><path d="M24 56H76M26 68H74M28 80H72"/>'
     '<path d="M34 44L38 86M50 44V86M66 44L62 86"/>'),
    # ------------------------------------------------------------------
    # Events
    # ------------------------------------------------------------------
    ("karari_1898", "Battle of Karari, 2 September 1898", "معركة كرري ١٨٩٨", EVENTS, "Karari, north of Omdurman",
     '<path d="M30 90V12M30 6L26 14H34ZM30 18H78L70 34L78 50H30"/>'
     f'<text x="52" y="40" font-size="13" {AR}>كرري</text>'
     '<text x="58" y="76" font-size="12" font-family="sans-serif" class="f">1898</text>'),
    ("huna_omdurman", "Radio Omdurman: 'Huna Omdurman' (since 1940)", "هنا أم درمان", EVENTS, "Omdurman",
     '<path d="M50 16L38 70H62ZM44 44H56M41 57H59M50 16L44 44L59 57L38 70"/><circle cx="50" cy="12" r="3"/>'
     '<path d="M36 16Q30 22 36 30M64 16Q70 22 64 30M28 10Q18 22 28 36M72 10Q82 22 72 36"/>'
     f'<text x="50" y="90" font-size="13" {AR}>هنا أم درمان</text>'),
    ("october_1964", "October Revolution, 21 October 1964", "ثورة أكتوبر ١٩٦٤", EVENTS, "Khartoum",
     '<rect x="16" y="20" width="58" height="66" rx="4"/><path d="M28 14V26M62 14V26M16 34H74"/>'
     '<text x="45" y="64" font-size="26" font-family="sans-serif" text-anchor="middle" class="f">21</text>'
     f'<text x="45" y="80" font-size="10" {AR}>أكتوبر 1964</text>'
     '<path d="M72 30Q90 22 92 6Q76 8 72 30ZM72 30L86 14"/>'),
    ("april_1985", "April Uprising, 6 April 1985", "انتفاضة أبريل ١٩٨٥", EVENTS, "Khartoum",
     '<path d="M14 18V90M86 18V90M14 22Q50 30 86 22V46Q50 54 14 46Z"/>'
     f'<text x="50" y="43" font-size="12" {AR}>أبريل 1985</text>'
     '<circle cx="28" cy="66" r="5"/><circle cx="50" cy="64" r="5"/><circle cx="72" cy="66" r="5"/>'
     '<path d="M20 86Q28 72 36 86M42 84Q50 70 58 84M64 86Q72 72 80 86"/>'),
    ("afcon_1970", "Sudan wins the Africa Cup of Nations, 1970", "كأس الأمم الأفريقية ١٩٧٠", EVENTS, "Khartoum",
     '<path d="M30 14H70V28Q70 50 50 54Q30 50 30 28ZM30 20Q16 20 18 32Q20 40 32 40M70 20Q84 20 82 32Q80 40 68 40"/>'
     '<path d="M46 54V66H54V54M36 66H64V76H36ZM32 76H68V84H32Z"/>'
     '<text x="50" y="36" font-size="11" font-family="sans-serif" text-anchor="middle" class="f">1970</text>'),
    ("december_2018", "December Revolution begins in Atbara, 19 December 2018", "ثورة ديسمبر ٢٠١٨", EVENTS, "Atbara, then all of Sudan",
     '<path d="M16 58Q16 28 50 28Q84 28 84 58ZM12 58H88M32 46L40 36M46 46L54 36M60 46L68 36"/>'
     f'<text x="50" y="84" font-size="15" {AR}>19 ديسمبر</text>'),
    ("tasgut_bas", "'Tasgut bas' (just fall, that's all)", "تسقط بس", EVENTS, "All of Sudan, 2018-2019",
     '<rect x="6" y="22" width="66" height="56"/><path d="M6 36H72M6 64H72M24 22V36M50 22V36M36 64V78M60 64V78"/>'
     f'<text x="39" y="56" font-size="12" {AR}>تسقط بس</text>'
     '<path d="M78 46H90V88H78ZM80 46V40H88V46"/><circle class="f" cx="76" cy="32" r="1.2"/><circle class="f" cx="72" cy="36" r="1.2"/><circle class="f" cx="70" cy="28" r="1.2"/>'),
    ("freedom_peace_justice", "'Freedom, peace and justice', the revolution's slogan", "حرية سلام وعدالة", EVENTS, "All of Sudan, 2018-2019",
     '<rect x="14" y="8" width="72" height="56" rx="3"/><path d="M50 64V94M42 94H58"/>'
     f'<text x="50" y="27" font-size="13" {AR}>حرية</text>'
     f'<text x="50" y="43" font-size="13" {AR}>سلام</text>'
     f'<text x="50" y="59" font-size="13" {AR}>وعدالة</text>'),
    ("sit_in_2019", "The sit-in at the army headquarters, 6 April 2019", "اعتصام القيادة العامة ٢٠١٩", EVENTS, "Khartoum",
     '<path d="M10 80L34 44L58 80ZM34 44V80M50 80L68 52L88 80M68 52V80M34 44V14M34 14Q44 10 54 14V28Q44 24 34 28"/>'
     '<path d="M34 19Q44 15 54 19M34 23Q44 19 54 23M6 80H94"/>'
     f'<text x="50" y="95" font-size="12" {AR}>6 أبريل</text>'),
    ("kandaka", "The kandaka on the car roof, April 2019", "الكنداكة فوق السيارة", EVENTS, "Khartoum",
     '<path d="M10 86V74Q12 66 22 66H30L38 58H66L74 66H84Q90 66 90 74V86Z"/><circle cx="26" cy="86" r="6"/><circle cx="74" cy="86" r="6"/>'
     '<path d="M44 58Q42 40 46 30L44 20Q44 12 50 12Q56 12 56 20L54 30Q60 40 58 58Z"/><path d="M47 22Q47 28 50 28Q53 28 53 22M55 32L68 16M67 17L68 11"/>'
     '<path d="M46 34Q52 44 57 46"/>'),
    # ------------------------------------------------------------------
    # Second hundred: places & buildings
    # ------------------------------------------------------------------
    ("khatmiyya_mosque", "Khatmiyya Mosque at the foot of the Taka mountains", "مسجد الختمية بكسلا", PLACES, "Kassala",
     '<path d="M4 70Q8 40 24 42Q30 24 44 32M58 30Q72 18 84 32Q96 36 96 70M4 86H96"/>'
     '<path d="M30 86V60H66V86M38 60Q38 46 48 44Q58 46 58 60M48 44V38M72 86V44L75 38L78 44V86M44 86V74Q48 70 52 74V86"/>'),
    ("fasher_palace", "Sultan Ali Dinar's palace, El Fasher", "قصر السلطان علي دينار بالفاشر", PLACES, "El Fasher, Darfur",
     '<path d="M6 86H94M14 86V38H86V86M14 38V32H86V38M14 62H86"/>'
     '<path d="M20 60V50A5 5 0 0 1 30 50V60M36 60V50A5 5 0 0 1 46 50V60M54 60V50A5 5 0 0 1 64 50V60M70 60V50A5 5 0 0 1 80 50V60"/>'
     '<path d="M44 86V72Q50 66 56 72V86M22 72H30V80H22ZM70 72H78V80H70Z"/>'),
    ("obeid_cathedral", "El Obeid Cathedral", "كاتدرائية الأبيض", PLACES, "El Obeid, North Kordofan",
     '<path d="M6 86H94M18 86V28H34V86M66 86V28H82V86M18 28L26 16L34 28M66 28L74 16L82 28M26 16V8M23 11H29M74 16V8M71 11H77"/>'
     '<path d="M34 46L50 34L66 46V86M34 46V86"/><circle cx="50" cy="56" r="6"/><path d="M44 86V74Q50 68 56 74V86M24 44V52M76 44V52"/>'),
    ("st_matthews", "St Matthew's Cathedral, Khartoum", "كاتدرائية القديس متى بالخرطوم", PLACES, "Khartoum",
     '<path d="M6 86H94M18 86V52H42M58 52H82V86M18 52L30 40L42 52M58 52L70 40L82 52M42 86V28H58V86M42 28L50 8L58 28"/>'
     '<path d="M24 76V66L27 62L30 66V76M70 76V66L73 62L76 66V76M46 86V74L50 68L54 74V86M47 44V36L50 32L53 36V44"/>'),
    ("friendship_hall", "Friendship Hall (Qaat al-Sadaqa)", "قاعة الصداقة", PLACES, "Khartoum",
     '<path d="M4 86H96M8 38H92V46H8ZM12 46V86M20 46V86M28 46V86M36 46V86M44 46V86M52 46V86M60 46V86M68 46V86M76 46V86M84 46V86M88 46V86"/>'
     '<path d="M8 74H92"/><path d="M6 94Q12 90 18 94T30 94T42 94T54 94T66 94T78 94T90 94"/>'),
    ("national_museum", "National Museum, with the Buhen temple in its garden", "المتحف القومي السوداني", PLACES, "Khartoum",
     '<path d="M4 86H96M40 86V30H92V86M40 40H92M48 86V70H60V86M68 52H84V60H68Z"/>'
     '<path d="M8 86V60H34V86M6 60H36V54H6ZM14 86V60M21 86V60M28 86V60"/>'),
    ("grand_hotel", "The Grand Hotel on the Nile", "الفندق الكبير", PLACES, "Khartoum",
     '<path d="M4 86H96M12 86V34H74V86M12 60H74M8 34H78"/>'
     '<path d="M18 58V46A4 4 0 0 1 26 46V58M32 58V46A4 4 0 0 1 40 46V58M46 58V46A4 4 0 0 1 54 46V58M60 58V46A4 4 0 0 1 68 46V58"/>'
     '<path d="M18 86V72A4 4 0 0 1 26 72V86M32 86V72A4 4 0 0 1 40 72V86M46 86V72A4 4 0 0 1 54 72V86M60 86V72A4 4 0 0 1 68 72V86"/>'
     '<path d="M86 86Q84 64 88 46M88 46Q78 40 72 46M88 46Q96 40 98 48M88 46Q84 36 78 34M88 46Q92 36 98 36"/>'),
    ("el_kurru", "Painted royal tombs of El-Kurru", "مقابر الكرو الملكية", PLACES, "Near Karima, Northern State",
     '<path d="M4 40H40M64 40H96M54 40L60 22H68L74 40"/>'
     '<path d="M10 40V46H30V52H40V58H50V64H60V70H70V88M70 70H92V88H70"/><path d="M78 76Q81 72 84 76Q81 80 78 76Z"/>'),
    ("tombos_statue", "The unfinished statue at Tombos quarry", "تمثال تمبس غير المكتمل", PLACES, "Tombos, Northern State",
     '<circle cx="22" cy="56" r="8"/><path d="M16 50L10 38L24 46M30 50H82Q90 50 90 58Q90 66 82 66H30M36 52L48 64M48 52L36 64"/>'
     '<path d="M4 78H96L90 66M10 78L14 70M60 72L64 68M74 72L78 68"/>'),
    ("erkowit", "Erkowit, the misty summer resort", "مصيف أركويت", PLACES, "Red Sea hills",
     '<path d="M4 76Q20 50 36 60Q50 40 66 54Q80 44 96 62"/><path d="M60 56V46L67 40L74 46V54M64 56V50H70V55"/>'
     '<path d="M12 30Q12 22 20 22Q24 16 30 22Q38 22 36 30ZM58 22Q58 16 64 16Q68 12 72 16Q78 16 76 22Z"/><path d="M8 84H40M52 90H92M24 92H44"/>'),
    ("port_sudan_harbour", "Cranes of Port Sudan harbour", "ميناء بورتسودان", PLACES, "Port Sudan",
     '<path d="M22 66V24M30 66V24M22 32L30 40M30 32L22 40M22 48L30 56M30 48L22 56M16 24H86M30 24L48 14M22 24V18M70 24V40"/>'
     '<path d="M66 40H74V46H66ZM40 66H94L88 78H46ZM50 66V58H62V66M64 66V56H76V66M78 66V60H88V66"/>'
     '<path d="M4 88Q10 84 16 88T28 88T40 88T52 88T64 88T76 88T88 88"/>'),
    ("halfa_steamer", "The Wadi Halfa river steamer", "باخرة وادي حلفا", PLACES, "Lake Nubia, Wadi Halfa",
     '<path d="M8 70H92L84 80H16ZM20 70V58H76V70M30 58V48H64V58M48 48V32H56V48"/>'
     '<circle cx="56" cy="24" r="4"/><circle cx="64" cy="16" r="3"/><path d="M26 64H30M36 64H40M46 64H50M56 64H60M66 64H70"/>'
     '<path d="M4 88Q10 84 16 88T28 88T40 88T52 88T64 88T76 88T88 88"/>'),
    ("gedaref_fields", "Sorghum fields of Gedaref", "حقول الذرة بالقضارف", PLACES, "Gedaref",
     '<path d="M4 44H96M50 44L12 92M50 44L32 92M50 44V92M50 44L68 92M50 44L88 92"/><circle cx="76" cy="24" r="8"/>'
     '<path d="M14 44V22M14 28Q8 24 6 28M14 32Q20 28 22 32M24 44V26M24 32Q30 28 32 32"/><ellipse cx="14" cy="18" rx="3" ry="5"/><ellipse cx="24" cy="22" rx="3" ry="5"/>'),
    ("kenana_sugar", "Kenana sugar cane and factory", "سكر كنانة", PLACES, "White Nile State",
     '<path d="M40 86V60L52 52V60L64 52V60L76 52V86ZM80 86V28H88V86M34 86H94M48 72H56M62 72H70"/>'
     '<circle cx="84" cy="20" r="4"/><circle cx="90" cy="12" r="3"/><path d="M14 90V28M24 90V34M10 44H18M10 62H18M20 50H28M20 70H28M14 28Q4 22 2 28M24 34Q32 26 36 32"/>'),
    ("gezira_canal", "Gezira Scheme canals", "قنوات مشروع الجزيرة", PLACES, "Gezira",
     '<path d="M30 92L44 40M70 92L56 40M36 50H64V40H36ZM40 50V60M60 50V60"/>'
     '<path d="M40 72Q44 68 48 72T56 72M38 84Q42 80 46 84T54 84T62 84M4 40H36M64 40H96"/>'
     '<path d="M14 40V30M14 30Q10 24 14 20Q18 24 14 30M86 40V30M86 30Q82 24 86 20Q90 24 86 30"/>'),
    ("nile_street", "Nile Street and its neem trees", "شارع النيل", PLACES, "Khartoum",
     '<path d="M4 64H96M18 64V48M50 64V48M82 64V48"/><circle cx="18" cy="38" r="11"/><circle cx="50" cy="38" r="11"/><circle cx="82" cy="38" r="11"/>'
     '<path d="M34 64V36M30 36H38"/><path d="M6 80Q12 76 18 80T30 80T42 80T54 80T66 80T78 80T90 80M10 90Q16 86 22 90T34 90T46 90T58 90T70 90T82 90"/>'),
    ("khartoum_airport", "Khartoum airport", "مطار الخرطوم", PLACES, "Khartoum",
     '<path d="M14 54L70 30Q80 26 84 30Q86 34 78 38L24 62ZM46 44L34 26H42L60 38M40 56L46 70H54L58 48M18 56L10 46H16L24 52"/>'
     '<path d="M76 90V70H72L70 62H90L88 70H84V90M70 90H90M6 90H60"/>'),
    ("toteel_spring", "Toteel spring: drink, and you will come back", "عين توتيل بكسلا", PLACES, "Kassala",
     '<path d="M8 62Q18 26 50 22Q82 26 92 62"/><path d="M50 62Q44 70 52 78"/><ellipse cx="50" cy="84" rx="24" ry="6"/>'
     '<path d="M30 44Q34 52 32 58M66 40Q64 50 70 56M80 72H90L88 82H82Z"/>'),
    ("tukul_huts", "Round tukul huts", "القطاطي", PLACES, "Kordofan & Darfur",
     '<path d="M12 86V60H44V86M8 60L28 30L48 60M24 86V72H32V86M56 86V66H82V86M52 66L69 42L86 66M4 86H96"/>'
     '<path d="M18 52L24 44M28 52L32 40M38 52L36 44M62 60L66 54M74 60L72 54"/>'),
    ("jebel_marra_falls", "Waterfalls of Jebel Marra", "شلالات جبل مرة", PLACES, "Darfur",
     '<path d="M6 30H44V88M56 88V30H94M46 30Q48 54 46 82M50 30V84M54 30Q52 54 54 82"/>'
     '<path d="M32 92Q38 88 44 92T56 92T68 92M16 30V20M16 20Q10 14 16 8Q22 14 16 20M84 30V18M84 18Q78 12 84 6Q90 12 84 18"/>'),
    ("bayuda_desert", "Dunes of the Bayuda desert", "صحراء بيوضة", PLACES, "Between Merowe and Khartoum",
     '<path d="M4 66Q30 46 50 60Q70 46 96 62M4 84Q36 68 60 78Q80 70 96 78M64 46L72 30L80 46"/><circle cx="26" cy="26" r="8"/>'
     '<path d="M26 12V14M40 26H38M14 26H12M36 16L35 17M16 16L17 17"/>'),
    ("kosti_bridge", "Kosti bridge over the White Nile", "كبري كوستي", PLACES, "Kosti, White Nile State",
     '<path d="M4 62H96M8 62Q22 40 36 62M36 62Q50 40 64 62M64 62Q78 40 92 62M15 52V62M22 47V62M29 52V62M43 52V62M50 47V62M57 52V62M71 52V62M78 47V62M85 52V62"/>'
     '<path d="M36 62V78M64 62V78M6 86Q12 82 18 86T30 86T42 86T54 86T66 86T78 86T90 86"/>'),
    ("mogran_park", "The Ferris wheel of Al-Mogran family park", "حديقة المقرن العائلية", PLACES, "Khartoum",
     '<circle cx="50" cy="40" r="28"/><circle cx="50" cy="40" r="4"/><path d="M50 12V68M22 40H78M30 20L70 60M70 20L30 60M50 40L32 88M50 40L68 88M24 88H76"/>'
     '<rect x="46" y="8" width="8" height="7"/><rect x="74" y="36" width="8" height="7"/><rect x="18" y="36" width="8" height="7"/><rect x="66" y="58" width="8" height="7"/><rect x="26" y="58" width="8" height="7"/><rect x="66" y="16" width="8" height="7"/><rect x="26" y="16" width="8" height="7"/>'),
    ("stadium", "The football stadiums of Omdurman", "استادات أم درمان", PLACES, "Omdurman",
     '<ellipse cx="50" cy="62" rx="40" ry="18"/><ellipse cx="50" cy="62" rx="28" ry="10"/><path d="M50 52V72M12 62V22M88 62V22"/>'
     '<rect x="6" y="14" width="12" height="8"/><rect x="82" y="14" width="12" height="8"/><path d="M10 18H14M86 18H90M18 56L22 60M78 56L82 60"/>'),
    ("khartoum_tram", "The old Khartoum tram", "ترام الخرطوم", PLACES, "Khartoum",
     '<path d="M4 18H96M50 18V34M42 26L58 34"/><rect x="14" y="34" width="72" height="38" rx="6"/>'
     '<path d="M20 42H32V54H20ZM38 42H50V54H38ZM56 42H68V54H56ZM74 42H80V70M14 62H74"/><circle cx="30" cy="76" r="5"/><circle cx="70" cy="76" r="5"/><path d="M4 84H96"/>'),
    ("gash_gardens", "Fruit gardens on the Gash river", "بساتين القاش بكسلا", PLACES, "Kassala",
     '<path d="M30 86V44M30 44Q14 40 8 50M30 44Q18 30 22 18M30 44Q34 28 46 22M30 44Q46 42 52 52M30 60Q36 56 38 64Q32 70 30 60Z"/>'
     '<path d="M64 86V60M64 60Q52 60 56 48Q60 38 70 42Q80 40 82 50Q84 60 72 60Z"/><circle class="f" cx="62" cy="50" r="2"/><circle class="f" cx="72" cy="48" r="2"/>'
     '<path d="M4 92Q12 88 20 92T36 92T52 92T68 92T84 92T100 92"/>'),

    # ------------------------------------------------------------------
    # Second hundred: people
    # ------------------------------------------------------------------
    ("khalda_zahir", "Khalda Zahir: Sudan's first woman doctor", "خالدة زاهر", PEOPLE, "Omdurman",
     '<path d="M30 12V38Q30 54 46 54Q62 54 62 38V12M26 12H34M58 12H66M46 54V68Q46 82 60 82Q72 82 72 72V66"/>'
     '<circle cx="72" cy="60" r="7"/><circle cx="72" cy="60" r="2.5"/>'),
    ("gadalla_gubara", "Gadalla Gubara: pioneer of Sudanese cinema", "جاد الله جبارة", PEOPLE, "Khartoum",
     '<rect x="20" y="42" width="44" height="28" rx="3"/><circle cx="32" cy="30" r="10"/><circle cx="56" cy="30" r="10"/>'
     '<circle cx="32" cy="30" r="2.5"/><circle cx="56" cy="30" r="2.5"/><path d="M64 50L82 42V70L64 62M42 70L32 92M42 70L52 92M42 70V92"/>'),
    ("mo_ibrahim", "Mo Ibrahim: mobile phones across Africa", "محمد إبراهيم (مو إبراهيم)", PEOPLE, "Born in Sudan",
     '<rect x="32" y="22" width="32" height="64" rx="6"/><rect x="37" y="30" width="22" height="20" rx="2"/><path d="M58 22V12"/>'
     '<circle class="f" cx="41" cy="58" r="1.8"/><circle class="f" cx="48" cy="58" r="1.8"/><circle class="f" cx="55" cy="58" r="1.8"/>'
     '<circle class="f" cx="41" cy="66" r="1.8"/><circle class="f" cx="48" cy="66" r="1.8"/><circle class="f" cx="55" cy="66" r="1.8"/>'
     '<circle class="f" cx="41" cy="74" r="1.8"/><circle class="f" cx="48" cy="74" r="1.8"/><circle class="f" cx="55" cy="74" r="1.8"/>'
     '<path d="M68 16Q74 20 72 28M74 10Q84 18 80 32"/>'),
    ("leila_aboulela", "Leila Aboulela: novels between Khartoum and Scotland", "ليلى أبو العلا", PEOPLE, "Khartoum & Aberdeen",
     '<path d="M14 70H86V86H14ZM22 50H78V70H22ZM30 32H70V50H30Z"/>'
     f'<text x="50" y="66" font-size="15" {AR}>ع</text>'
     '<text x="50" y="84" font-size="13" font-family="serif" text-anchor="middle" class="f">A</text><path d="M36 42H64"/>'),
    ("rashid_diab", "Rashid Diab: painter", "راشد دياب", PEOPLE, "Wad Madani & Khartoum",
     '<path d="M32 92L44 18M68 92L56 18M50 14V92M22 70H78"/><rect x="22" y="26" width="56" height="40"/>'
     '<circle cx="62" cy="38" r="6"/><path d="M26 62Q38 44 48 56Q56 48 74 62"/>'),
    ("sharhabil_ahmed", "Sharhabil Ahmed: the King of Sudanese Jazz", "شرحبيل أحمد", PEOPLE, "Omdurman",
     '<path d="M22 64Q14 72 20 82Q28 92 40 86Q50 82 50 72Q58 70 58 62Q58 54 50 54Q44 46 34 52Q26 56 22 64Z"/>'
     '<path d="M48 56L78 18M52 60L82 22M78 18L84 10L90 16L82 22M30 66L40 76M35 62L45 72"/><circle class="f" cx="28" cy="80" r="2"/>'),
    ("sayed_khalifa", "Sayed Khalifa: 'Al-Mambo al-Sudani'", "سيد خليفة", PEOPLE, "Gezira & Khartoum",
     '<ellipse cx="34" cy="34" rx="14" ry="18" transform="rotate(-20 34 34)"/><ellipse cx="66" cy="34" rx="14" ry="18" transform="rotate(20 66 34)"/>'
     '<path d="M40 50L52 86M60 50L48 86M28 26L32 30M70 26L66 30M24 38L28 40M74 38L72 40"/>'),
    ("fadil_saeed", "Al-Fadil Saeed: laughter on the Sudanese stage", "الفاضل سعيد", PEOPLE, "Omdurman",
     '<path d="M12 22H44V44Q44 62 28 62Q12 62 12 44ZM56 38H88V60Q88 78 72 78Q56 78 56 60Z"/>'
     '<path d="M20 34L24 32M32 32L36 34M20 50Q28 44 36 50M64 50L68 48M76 48L80 50M64 70Q72 64 80 70"/>'),
    ("abubaker_kaki", "Abubaker Kaki: world junior 800 m record", "أبوبكر كاكي", PEOPLE, "Kordofan",
     '<path d="M18 66Q20 54 34 54L52 44Q60 40 66 46L72 54Q86 56 90 64V70H18Z"/><path d="M26 70V75M38 70V75M50 70V75M62 70V75M74 70V75M86 70V75"/>'
     '<path d="M50 48L56 54M56 46L62 52M4 48H16M2 58H12M6 38H14"/>'),
    ("sokoor_al_jediane", "Sokoor al-Jediane, the national football team", "صقور الجديان", PEOPLE, "All of Sudan",
     '<path d="M30 18L14 30L22 42L32 36V86H68V36L78 42L86 30L70 18Q60 26 50 26Q40 26 30 18Z"/>'
     '<text x="50" y="68" font-size="22" font-family="sans-serif" text-anchor="middle" class="f">10</text>'),
    ("abdallah_al_tayeb", "Abdallah al-Tayeb: scholar of the Arabic language", "عبد الله الطيب", PEOPLE, "Ed Damer",
     '<path d="M26 88L74 48M74 88L26 48M20 44Q35 36 50 44Q65 36 80 44V52Q65 44 50 52Q35 44 20 52ZM50 44V52"/>'
     '<path d="M26 44Q36 40 46 44M54 44Q64 40 74 44"/>'),
    ("mahmoud_abdel_aziz", "Mahmoud Abdel Aziz, 'al-Hoot' (the whale)", "محمود عبد العزيز (الحوت)", PEOPLE, "Khartoum",
     '<path d="M8 58Q8 34 38 34Q64 34 78 50L92 40L88 56L94 72L78 62Q64 78 38 78Q8 78 8 58Z"/>'
     '<circle class="f" cx="26" cy="52" r="2"/><path d="M14 64Q22 66 30 62M34 30Q30 22 36 16M40 30Q42 20 48 18"/>'
     '<path d="M66 26V12L74 10V24"/><circle class="f" cx="64" cy="26" r="2.4"/><circle class="f" cx="72" cy="24" r="2.4"/>'),

    # ------------------------------------------------------------------
    # Second hundred: customs & traditions
    # ------------------------------------------------------------------
    ("dukhan", "Dukhan: the talih-wood smoke bath", "الدخان", CUSTOMS, "All of Sudan",
     '<path d="M12 90Q12 30 50 26Q88 30 88 90M8 90H92"/><path d="M38 90L42 78H58L62 90M44 78V72H56V78"/>'
     '<path d="M46 68Q40 60 48 54Q56 48 50 40M56 68Q62 60 56 52"/>'),
    ("kohl", "Kohl and the mirwad", "الكحل والمرود", CUSTOMS, "All of Sudan",
     '<path d="M40 42Q28 52 32 72Q36 86 50 86Q64 86 68 72Q72 52 60 42V32H40ZM38 32H62M50 32V8"/><circle cx="50" cy="8" r="2.5"/>'
     '<path d="M70 22Q80 14 90 22Q80 30 70 22Z"/><circle class="f" cx="80" cy="22" r="2.5"/>'),
    ("mushat", "Mushat: braiding the hair", "المشاط", CUSTOMS, "All of Sudan",
     '<path d="M30 42Q30 14 50 14Q70 14 70 42M50 14V30M40 18L44 32M60 18L56 32"/>'
     '<path d="M34 42V82M40 44V86M46 44V88M54 44V88M60 44V86M66 42V82"/>'
     '<circle class="f" cx="34" cy="84" r="2"/><circle class="f" cx="40" cy="88" r="2"/><circle class="f" cx="46" cy="90" r="2"/>'
     '<circle class="f" cx="54" cy="90" r="2"/><circle class="f" cx="60" cy="88" r="2"/><circle class="f" cx="66" cy="84" r="2"/>'),
    ("eid_cookies", "Baking Eid cookies (khabeez al-eid)", "خبيز العيد", CUSTOMS, "All of Sudan",
     '<path d="M8 60L20 44H92L80 60ZM8 60V66H80V60M80 66L92 50V44"/>'
     '<ellipse cx="28" cy="52" rx="6" ry="3"/><ellipse cx="46" cy="52" rx="6" ry="3"/><ellipse cx="64" cy="52" rx="6" ry="3"/>'
     '<circle cx="50" cy="24" r="12"/><path d="M50 15L52.5 21L59 21L54 25L56 31L50 27.5L44 31L46 25L41 21L47.5 21Z"/>'),
    ("eid_sheep", "The Eid al-Adha sheep", "خروف العيد", CUSTOMS, "All of Sudan",
     '<path d="M24 56Q18 48 26 42Q28 32 40 34Q46 26 56 32Q68 28 72 40Q80 44 76 56Q72 66 60 64Q50 70 40 64Q28 66 24 56Z"/>'
     '<path d="M72 42Q82 36 88 44Q88 54 80 54Q74 54 74 50M80 40Q86 34 80 30M34 64V84M44 66V84M58 66V84M66 62V84"/><circle class="f" cx="82" cy="45" r="1.4"/>'),
    ("nafeer", "Nafeer: neighbours working together", "النفير", CUSTOMS, "Rural Sudan",
     '<path d="M24 14L66 70M76 14L34 70M16 22L30 8M70 8L84 22"/>'
     '<path d="M22 66H78L72 92H28ZM24 76H76M26 86H74"/>'),
    ("ibreeq", "Ibreeq and tasht: washing hands before the meal", "الإبريق والطشت", CUSTOMS, "All of Sudan",
     '<path d="M30 18H50L46 36Q60 42 60 56V80Q60 88 52 88H28Q20 88 20 80V56Q20 42 34 36Z"/>'
     '<path d="M30 20H18Q12 20 12 28V42Q12 48 22 46M20 60H60M30 62V86M40 62V87M50 62V86"/>'
     '<path d="M54 44L74 20M60 50L80 26M74 20L80 26"/><path d="M78 34V40M78 48V54M78 62V68"/>'
     '<path d="M64 80H98Q94 92 81 92Q68 92 64 80Z"/>'),
    ("dafori", "Dafori: street football with stone goalposts", "الدافوري", CUSTOMS, "Every neighbourhood",
     '<circle cx="50" cy="56" r="13"/><path d="M50 49L56 53L54 60H46L44 53Z"/>'
     '<ellipse cx="14" cy="80" rx="7" ry="5"/><ellipse cx="86" cy="80" rx="7" ry="5"/><path d="M4 86H96M30 52H20M30 60H16M70 70Q78 66 84 72"/>'),
    ("kotshina", "Card games (kotshina)", "الكوتشينة", CUSTOMS, "All of Sudan",
     '<rect x="20" y="24" width="32" height="46" rx="4" transform="rotate(-18 36 47)"/><rect x="34" y="20" width="32" height="46" rx="4"/>'
     '<rect x="48" y="24" width="32" height="46" rx="4" transform="rotate(18 64 47)"/>'
     '<path d="M50 50Q42 42 46 38Q50 36 50 40Q50 36 54 38Q58 42 50 50Z"/><path d="M62 76Q50 82 38 76"/>'),
    ("domino", "Dominoes (al-dimna)", "الضمنة", CUSTOMS, "Cafes & neighbourhoods",
     '<rect x="14" y="28" width="30" height="56" rx="4" transform="rotate(-12 29 56)"/><rect x="54" y="22" width="30" height="56" rx="4" transform="rotate(10 69 50)"/>'
     '<path d="M18 56L42 50M58 50L82 54"/><circle class="f" cx="26" cy="40" r="2.6"/><circle class="f" cx="32" cy="46" r="2.6"/><circle class="f" cx="30" cy="68" r="2.6"/>'
     '<circle class="f" cx="64" cy="34" r="2.6"/><circle class="f" cx="76" cy="38" r="2.6"/><circle class="f" cx="62" cy="62" r="2.6"/><circle class="f" cx="74" cy="64" r="2.6"/><circle class="f" cx="68" cy="70" r="2.6"/>'),
    ("sibha", "Sibha prayer beads", "السبحة", CUSTOMS, "All of Sudan",
     beads(50, 42, 26, 20, 16) +
     '<path d="M50 62V72M44 72H56L54 92H46Z M48 76V90M52 76V90"/>'),
    ("kite", "Paper kites (al-tayyara al-waraq)", "الطيارة الورق", CUSTOMS, "Children everywhere",
     '<path d="M50 10L72 36L50 70L28 36ZM50 10V70M28 36H72M50 70Q40 78 50 84Q60 90 50 96"/>'
     '<path d="M44 76L50 80L44 84ZM56 86L50 90L56 94Z"/>'),
    ("karo", "The karo donkey cart", "الكارو", CUSTOMS, "Towns & villages",
     '<path d="M16 52Q14 40 26 40H42Q50 40 50 50Q50 56 44 56H22Q16 56 16 52ZM20 44L10 32L4 36L8 42L16 46M10 32L8 22M12 33L14 23"/>'
     '<path d="M22 56V76M28 56V76M40 56V76M46 56V76M50 48L58 54"/>'
     '<path d="M58 54H94V60H58ZM64 54V40Q64 36 76 36Q88 36 88 40V54M64 44H88"/><circle cx="76" cy="70" r="9"/><circle cx="76" cy="70" r="2"/>'),
    ("amjad", "The Amjad minibus taxi", "الأمجاد", CUSTOMS, "Khartoum",
     '<path d="M56 32L8 40Q4 41 4 45V68Q4 70 8 70H56"/>'
     '<path d="M56 32Q56 26 61 26H89Q94 26 94 32V68Q94 72 90 72H60Q56 72 56 68Z"/>'
     '<path d="M62 33H88V50H62ZM40 39L52 37.5V52H40ZM25 41L36 39.8V53H25ZM10 43L21 42V54H10ZM38 39V68M4 62L56 64"/>'
     '<circle cx="66" cy="59" r="4"/><circle cx="84" cy="59" r="4"/><path d="M72 57H78M72 61H78M54 69H96"/>'
     '<ellipse cx="46" cy="72" rx="6" ry="8"/><ellipse cx="14" cy="72" rx="4.5" ry="6.5"/><path d="M2 84H98"/>'),
    ("lorry", "The lorry: road trips to the villages", "اللوري", CUSTOMS, "Rural roads",
     '<path d="M8 72V40H60V72M60 72V48H76L88 60V72M8 50H60M8 60H60M66 52H76L82 60H66Z"/>'
     '<path d="M14 40Q18 32 24 40M28 40Q32 30 38 40M42 40Q46 32 52 40"/><circle cx="22" cy="74" r="7"/><circle cx="76" cy="74" r="7"/><path d="M4 82H96"/>'),
    ("siwan", "The siwan tent and its rows of chairs", "الصيوان", CUSTOMS, "Weddings & gatherings",
     '<path d="M8 34L50 16L92 34M8 34H92M8 34Q12 40 16 34T24 34T32 34T40 34T48 34T56 34T64 34T72 34T80 34T88 34M12 34V86M88 34V86"/>'
     '<path d="M24 86V74H32V64M24 74H32V86M44 86V74H52V64M44 74H52V86M64 86V74H72V64M64 74H72V86M4 88H96"/>'),
    ("tuqaba", "Tuqaba: the khalwa fire for night study", "التقابة", CUSTOMS, "Khalwas across Sudan",
     '<path d="M32 76Q29 62 38 56Q38 46 46 32Q51 46 56 54Q64 62 61 76Z"/><path d="M42 76Q40 68 47 62Q51 68 53 76"/>'
     '<circle class="f" cx="36" cy="26" r="1.4"/><circle class="f" cx="58" cy="20" r="1.4"/><circle class="f" cx="68" cy="36" r="1.4"/>'
     '<path d="M86 92V56M92 92V58M66 56Q62 42 74 36Q74 20 90 22Q100 26 98 38Q100 52 92 56H66ZM86 72L78 64"/>'
     '<path d="M5 96Q5 88 10 88Q15 88 15 96M21 96Q21 88 26 88Q31 88 31 96M37 96Q37 88 42 88Q47 88 47 96M53 96Q53 88 58 88Q63 88 63 96"/>'
     '<circle cx="10" cy="83" r="3"/><circle cx="26" cy="83" r="3"/><circle cx="42" cy="83" r="3"/><circle cx="58" cy="83" r="3"/>'),
    ("musaharati", "The Ramadan dawn drummer (al-musaharati)", "المسحراتي", CUSTOMS, "Ramadan nights",
     '<ellipse cx="36" cy="54" rx="20" ry="6"/><path d="M16 54V76Q36 86 56 76V54M24 48Q36 22 48 48"/><path d="M62 34L50 48M64 32L68 28"/>'
     '<circle cx="78" cy="52" r="4.5"/><path d="M78 57V76M78 64L70 70M78 64L88 66M78 76L73 90M78 76L83 90M88 66V60"/>'
     '<path d="M85 66H93V78H85Z"/><path d="M84 12A7 7 0 1 0 92 22A5.5 5.5 0 1 1 84 12Z"/><circle class="f" cx="14" cy="24" r="1.4"/><circle class="f" cx="26" cy="14" r="1.4"/>'),
    ("kushk", "The neighbourhood kiosk", "الكشك", CUSTOMS, "Cities across Sudan",
     '<path d="M20 86V36H80V86M14 36L20 26H80L86 36ZM28 46H72V66H28ZM20 66H80M4 86H96"/>'
     '<path d="M34 66V56H38V66M42 66V52H46V66M50 66V58H54V66M60 50H70V60H60Z"/>'),
    ("nile_fishermen", "Fishermen on the Nile", "صيادو النيل", CUSTOMS, "The Nile",
     '<path d="M20 66Q50 76 80 66L76 74Q50 82 24 74Z"/><circle cx="44" cy="36" r="5"/><path d="M44 42V66M44 50L58 40M44 50L36 42"/>'
     '<path d="M58 40Q80 30 88 62" stroke-dasharray="3 3"/><path d="M4 86Q10 82 16 86T28 86T40 86T52 86T64 86T76 86T88 86"/>'),
    ("mosquito_net", "Sleeping outside under the mosquito net", "النوم تحت الناموسية", CUSTOMS, "Summer nights",
     '<path d="M12 76H80M12 76V88M80 76V88M18 76V36H80V76M18 36L28 28H90L80 36M90 28V68L80 76" stroke-dasharray="4 2"/>'
     '<path d="M12 76H80V80H12Z"/><path d="M14 16A8 8 0 1 0 22 26A6 6 0 1 1 14 16Z"/><circle class="f" cx="40" cy="14" r="1.4"/><circle class="f" cx="56" cy="18" r="1.4"/>'
     '<circle cx="30" cy="66" r="4.5"/><path d="M36 70Q54 62 74 72M24 74H76"/>'),
    ("eid_prayer", "Eid prayer in the open air", "صلاة العيد", CUSTOMS, "All of Sudan",
     '<rect x="26" y="18" width="48" height="70" rx="2"/><path d="M34 52Q34 32 50 30Q66 32 66 52V80H34Z"/>'
     '<path d="M30 18V12M38 18V12M46 18V12M54 18V12M62 18V12M70 18V12M30 88V94M38 88V94M46 88V94M54 88V94M62 88V94M70 88V94"/>'),
    ("eid_clothes", "New clothes for Eid", "كسوة العيد", CUSTOMS, "All of Sudan",
     '<path d="M50 18Q50 10 56 12M50 18L20 32H80Z"/><path d="M38 32L28 88H72L62 32M44 32Q50 40 56 32M36 60H64"/>'
     '<path d="M82 88H94L92 82H84Z"/>'),
    ("furn", "The neighbourhood bakery (furn)", "الفرن", CUSTOMS, "Cities across Sudan",
     '<path d="M10 86V50Q10 22 46 22Q82 22 82 50V86ZM28 86V66Q28 50 46 50Q64 50 64 66V86"/>'
     '<path d="M40 82Q36 74 42 70Q42 76 46 74Q46 66 52 62Q54 72 52 82M60 70L94 40M88 34L98 44"/>'),

    # ------------------------------------------------------------------
    # Second hundred: food, crafts & nature
    # ------------------------------------------------------------------
    ("hilu_mur", "Hilu-mur, the Ramadan drink", "الحلو مر", NATURE, "All of Sudan",
     '<path d="M58 40L62 86H82L86 40ZM59 54H85M14 86V50Q14 40 24 38L28 30H42L46 38Q54 40 54 50V86ZM54 50Q62 50 60 62"/>'
     '<rect x="18" y="14" width="8" height="8" transform="rotate(15 22 18)"/><rect x="34" y="10" width="7" height="7" transform="rotate(-20 37 13)"/>'),
    ("gongolez", "Baobab fruit (gongolez)", "القنقليز", NATURE, "Kordofan",
     '<path d="M36 10V22M30 26Q20 36 24 58Q28 76 40 76Q52 74 52 56Q52 34 42 24Z"/>'
     '<path d="M62 50Q58 70 70 84Q82 84 86 70Q90 52 80 46Z"/><rect x="68" y="58" width="6" height="6"/><rect x="76" y="64" width="6" height="6"/><rect x="70" y="70" width="6" height="6"/>'),
    ("aradeib", "Aradeib (tamarind)", "العرديب", NATURE, "Kordofan & Darfur",
     '<path d="M14 36Q46 22 78 34Q86 40 82 46Q76 44 72 46Q66 42 60 46Q52 40 44 44Q36 38 28 42Q16 42 14 36Z"/>'
     '<path d="M20 70Q48 58 76 68Q82 74 78 78Q72 76 68 78Q62 74 56 78Q48 72 40 76Q32 70 24 74Q16 74 20 70Z"/>'),
    ("zalabia", "Zalabia with morning tea", "الزلابية والشاي", NATURE, "All of Sudan",
     '<ellipse cx="38" cy="70" rx="30" ry="10"/><path d="M22 66Q16 56 24 52Q30 46 36 54Q42 48 48 54Q56 52 54 62Q48 70 38 66Q30 72 22 66Z"/>'
     '<path d="M70 40L74 84H88L92 40ZM71 52H91M80 30Q76 24 80 18"/>'),
    ("sambousa", "Sambousa for iftar", "السمبوسة", NATURE, "Ramadan tables",
     '<ellipse cx="50" cy="72" rx="40" ry="12"/><path d="M22 66L38 34L54 66ZM46 66L62 30L78 66"/>'
     '<path d="M24 62L52 62M48 62L76 62M42 44L48 46M64 40L70 42"/>'),
    ("weika", "Dried okra (weika)", "الويكة", NATURE, "All of Sudan",
     '<path d="M10 20H90M24 20V26M50 20V26M76 20V26"/>'
     '<path d="M24 26Q16 48 24 74Q32 48 24 26ZM50 26Q42 52 50 82Q58 52 50 26ZM76 26Q68 46 76 70Q84 46 76 26ZM24 30V70M50 30V78M76 30V66"/>'),
    ("shaya", "Shaya: meat grilled over coals", "الشية", NATURE, "All of Sudan",
     '<path d="M10 40L90 40M10 56L90 56"/><rect x="22" y="34" width="10" height="12"/><rect x="40" y="34" width="10" height="12"/><rect x="58" y="34" width="10" height="12"/>'
     '<rect x="30" y="50" width="10" height="12"/><rect x="48" y="50" width="10" height="12"/><rect x="66" y="50" width="10" height="12"/>'
     '<path d="M14 72H86L80 84H20ZM30 78H34M46 78H50M62 78H66M40 26Q36 20 40 14M60 26Q64 20 60 14"/>'),
    ("watermelon", "Watermelon in the summer heat", "البطيخ", NATURE, "All of Sudan",
     '<path d="M8 40A42 42 0 0 0 92 40ZM14 40A36 36 0 0 0 86 40"/>'
     '<path d="M34 50L36 54M50 52L50 56M66 50L64 54M42 62L44 66M58 62L56 66M50 72V76"/>'),
    ("guava", "Guava", "الجوافة", NATURE, "Kassala & the Nile gardens",
     '<path d="M28 30Q12 44 18 64Q24 80 40 80Q58 80 62 62Q66 42 50 30Q40 24 28 30Z"/><path d="M40 28L44 22L48 28M42 22Q54 10 66 16Q56 26 44 22"/>'
     '<circle cx="76" cy="62" r="14"/><circle cx="76" cy="62" r="8"/><circle class="f" cx="74" cy="60" r="1.2"/><circle class="f" cx="79" cy="63" r="1.2"/><circle class="f" cx="75" cy="66" r="1.2"/>'),
    ("nubian_ibex", "Nubian ibex of the Red Sea hills", "الوعل النوبي", NATURE, "Red Sea hills",
     '<path d="M28 58Q30 46 50 48Q62 48 66 42L70 30L80 34L76 38L70 38L68 48Q66 60 54 62H34Q28 62 28 58Z"/>'
     '<path d="M70 30Q60 8 38 12M72 31Q66 14 48 14M32 62L30 86M38 62L40 86M56 62L54 86M62 60L66 86M78 38L80 44"/>'),
    ("kordofan_giraffe", "Kordofan giraffe", "زرافة كردفان", NATURE, "Dinder & southern Darfur",
     '<path d="M24 60Q26 50 40 50H58Q64 50 66 44L72 16H80L86 22L80 24L74 52Q72 62 62 62H30Q24 62 24 60Z"/>'
     '<path d="M30 62L28 92M36 62L38 92M58 62L56 92M64 60L68 92M74 16V10M78 16V10"/>'
     '<circle cx="36" cy="56" r="2.5"/><circle cx="48" cy="55" r="2.5"/><circle cx="60" cy="56" r="2.5"/><circle cx="70" cy="40" r="2"/><circle cx="73" cy="28" r="2"/>'),
    ("dugong", "Dugong of Dungonab Bay", "أطوم خليج دنقناب", NATURE, "Dungonab Bay, Red Sea",
     '<path d="M12 46Q20 32 44 34Q68 34 80 44L92 36V56L80 50Q66 62 44 60Q20 60 12 46Z"/><circle class="f" cx="22" cy="42" r="1.6"/>'
     '<path d="M36 56Q34 66 42 68M10 48Q14 52 18 50M20 96Q16 88 22 80Q18 74 22 68M32 96Q36 88 30 80Q34 74 30 70M64 96Q60 88 66 80Q62 74 66 70M76 96Q80 88 74 82"/>'),
    ("manta_ray", "Manta rays of Dungonab Bay", "شفنين المانتا", NATURE, "Dungonab Bay, Red Sea",
     '<path d="M50 34Q70 28 92 48Q74 54 60 56Q54 66 50 70Q46 66 40 56Q26 54 8 48Q30 28 50 34Z"/>'
     '<path d="M44 34L40 24M56 34L60 24M50 70V94"/><circle class="f" cx="42" cy="40" r="1.4"/><circle class="f" cx="58" cy="40" r="1.4"/>'),
    ("nile_crocodile", "Nile crocodile", "تمساح النيل", NATURE, "The Nile",
     '<path d="M8 52Q20 42 36 46H64Q80 46 96 62Q78 56 66 60H36Q20 62 8 52ZM8 52L30 54"/>'
     '<path d="M40 46L43 41L46 46L49 41L52 46L55 41L58 46L61 41L64 46M40 60L36 70M52 60L50 70M24 59L22 66"/><circle class="f" cx="26" cy="46" r="1.6"/>'),
    ("neem_tree", "Neem trees giving shade", "شجر النيم", NATURE, "Streets of every town",
     '<path d="M46 86V58L36 48M54 86V60L64 50"/>'
     '<path d="M18 48Q8 40 16 30Q16 18 30 18Q38 8 50 14Q62 8 70 18Q84 18 84 30Q92 40 82 48Q76 56 64 52Q56 60 46 54Q36 58 30 52Q22 56 18 48Z"/>'
     '<ellipse cx="50" cy="88" rx="30" ry="4"/>'),
    ("dinder_lion", "Lions of Dinder", "أسود الدندر", NATURE, "Dinder National Park",
     '<path d="M50 14L58 20L68 18L70 28L80 32L76 42L82 50L74 58L76 68L66 70L62 80L52 76L44 82L38 72L28 72L28 62L20 56L26 48L20 38L30 34L32 24L42 22Z"/>'
     '<circle cx="50" cy="48" r="16"/><circle class="f" cx="44" cy="44" r="1.8"/><circle class="f" cx="56" cy="44" r="1.8"/>'
     '<path d="M47 52H53L50 56ZM50 56V59M44 60Q50 64 56 60"/>'),
    ("ostrich", "Ostrich", "النعامة", NATURE, "Dinder & the savanna",
     '<path d="M22 54Q20 38 44 38Q62 38 64 50Q64 60 50 62H30Q22 62 22 54ZM60 44L66 16Q68 10 74 12L80 16L74 18L72 22L66 46"/>'
     '<path d="M40 62L36 88M50 62L56 88M30 88H40M52 88H62M24 46Q14 44 12 50"/><circle class="f" cx="72" cy="14" r="1.2"/>'),
    ("hammerhead", "Hammerhead sharks off Sanganeb", "قرش أبو مطرقة", NATURE, "Sanganeb, Red Sea",
     '<path d="M24 20Q50 14 76 20Q76 26 62 26H38Q24 26 24 20ZM44 26Q40 50 46 70Q48 80 50 86Q52 80 54 70Q60 50 56 26"/>'
     '<path d="M45 44L26 58L46 56M55 44L74 58L54 56M50 86L40 96M50 86L60 96"/><circle class="f" cx="26" cy="21" r="1.4"/><circle class="f" cx="74" cy="21" r="1.4"/>'),

    # ------------------------------------------------------------------
    # Second hundred: events
    # ------------------------------------------------------------------
    ("shaykan_1883", "Battle of Shaykan, November 1883", "معركة شيكان ١٨٨٣", EVENTS, "Near El Obeid, Kordofan",
     '<path d="M18 80L82 16M82 80L18 16M82 16L74 18L80 24M18 16L26 18L20 24"/><circle cx="50" cy="48" r="15"/><circle cx="50" cy="48" r="4"/>'
     f'<text x="50" y="96" font-size="12" {AR}>شيكان 1883</text>'),
    ("khartoum_1885", "Fall of Khartoum to the Mahdists, 26 January 1885", "تحرير الخرطوم ١٨٨٥", EVENTS, "Khartoum",
     '<path d="M10 80H90M16 80V48H70V80M16 60H70M42 48V14M42 14H70L64 22L70 30H42"/>'
     '<path d="M24 80V68A4 4 0 0 1 32 68V80M54 80V68A4 4 0 0 1 62 68V80"/>'
     f'<text x="50" y="96" font-size="11" {AR}>26 يناير 1885</text>'),
    ("graduates_congress_1938", "Graduates' General Congress, 1938", "مؤتمر الخريجين ١٩٣٨", EVENTS, "Omdurman",
     '<path d="M12 36L50 20L88 36L50 52ZM28 44V60Q50 70 72 60V44M88 36V56"/><circle class="f" cx="88" cy="58" r="2.4"/>'
     '<text x="50" y="90" font-size="13" font-family="sans-serif" text-anchor="middle" class="f">1938</text>'),
    ("independence_declared_1955", "Parliament declares independence, 19 December 1955", "إعلان الاستقلال من داخل البرلمان", EVENTS, "Khartoum",
     '<path d="M10 76H90M16 76V52H84V76M12 52L50 30L88 52M24 76V58M34 76V58M44 76V58M56 76V58M66 76V58M76 76V58M50 30V14M50 14H64V22H50"/>'
     f'<text x="50" y="94" font-size="11" {AR}>19 ديسمبر 1955</text>'),
    ("afcon_1957", "Khartoum hosts the first Africa Cup of Nations, 1957", "أول كأس أمم أفريقية بالخرطوم ١٩٥٧", EVENTS, "Khartoum",
     '<circle cx="50" cy="38" r="22"/><path d="M50 28L59 34L56 44H44L41 34ZM50 28V16M59 34L71 30M56 44L64 56M44 44L36 56M41 34L29 30"/>'
     '<path d="M18 70H82L76 78L82 86H18L24 78Z"/>'
     '<text x="50" y="82" font-size="10" font-family="sans-serif" text-anchor="middle" class="f">1957</text>'),
    ("sudan_tv_1962", "Sudan Television goes on air, 1962", "التلفزيون السوداني ١٩٦٢", EVENTS, "Omdurman",
     '<rect x="14" y="30" width="72" height="50" rx="6"/><rect x="20" y="36" width="46" height="38" rx="6"/><path d="M40 30L28 10M60 30L72 10M24 80L20 90M76 80L80 90"/>'
     '<circle cx="76" cy="46" r="3"/><circle cx="76" cy="58" r="3"/>'
     '<text x="43" y="60" font-size="11" font-family="sans-serif" text-anchor="middle" class="f">1962</text>'),
    ("atbara_train_2019", "The Atbara train arrives at the sit-in, April 2019", "قطار عطبرة إلى الاعتصام", EVENTS, "Atbara to Khartoum",
     '<rect x="8" y="46" width="84" height="26" rx="3"/><path d="M14 52H26V62H14ZM32 52H44V62H32ZM50 52H62V62H50ZM68 52H80V62H68Z"/>'
     '<circle cx="20" cy="40" r="4"/><circle cx="40" cy="40" r="4"/><circle cx="60" cy="40" r="4"/><circle cx="80" cy="40" r="4"/>'
     '<path d="M40 36V16L52 20L40 24M80 36V20M74 30L86 26M26 76H34M66 76H74M4 84H96"/>'),
    ("constitutional_document_2019", "Signing of the constitutional document, 17 August 2019", "توقيع الوثيقة الدستورية ٢٠١٩", EVENTS, "Khartoum",
     '<path d="M22 12H66L78 24V88H22ZM66 12V24H78M30 34H70M30 44H70M30 54H62M30 74Q36 66 40 74T50 72"/>'
     '<path d="M62 84L88 58L94 64L68 90H62Z"/><path d="M84 18L88 10M90 22L96 20M80 14L80 8"/>'),
    ("srss1_satellite_2019", "SRSS-1, Sudan's first satellite, 2019", "القمر الصناعي السوداني الأول ٢٠١٩", EVENTS, "Launched November 2019",
     '<rect x="40" y="38" width="20" height="20"/><path d="M8 40H36V56H8ZM64 40H92V56H64ZM15 40V56M22 40V56M29 40V56M71 40V56M78 40V56M85 40V56M36 48H40M60 48H64M50 38V28"/>'
     '<circle cx="50" cy="26" r="3"/><path d="M10 80Q50 96 90 80"/>'),
    ("flood_nafeer_1988", "The 1988 flood, and the nafeer that met it", "فيضان ١٩٨٨ والنفير", EVENTS, "Khartoum",
     '<path d="M16 60V40L34 26L52 40V60M28 60V48H40V60M4 64Q10 60 16 64T28 64T40 64T52 64T64 64T76 64T88 64T100 64"/>'
     '<path d="M58 78Q76 86 94 78L90 86Q76 92 62 86Z"/><circle cx="72" cy="66" r="4"/><path d="M72 70V80M72 74L82 68M4 92Q10 88 16 92T28 92T40 92T52 92"/>'
     '<text x="34" y="18" font-size="10" font-family="sans-serif" text-anchor="middle" class="f">1988</text>'),
    # ------------------------------------------------------------------
    # In memory: we will not forget
    # ------------------------------------------------------------------
    ("june_3_2019", "3 June 2019: the sit-in massacre", "مجزرة فض الاعتصام، ٣ يونيو ٢٠١٩", MEMORY, "Khartoum",
     '<path d="M6 62H94M14 62L36 30L58 62ZM36 30V62M70 62V40H80V62ZM75 40V37"/>'
     '<path d="M75 34Q69 27 75 18Q81 27 75 34Z"/>'
     f'<text x="50" y="86" font-size="13" {AR}>3 يونيو 2019</text>'),
    ("martyrs_mural", "Glory to the martyrs: the sit-in murals", "المجد للشهداء", MEMORY, "Khartoum & across Sudan",
     '<rect x="8" y="12" width="84" height="58" rx="2"/><circle cx="50" cy="32" r="8"/>'
     '<path d="M50 24Q44 32 50 40Q56 32 50 24M50 40V62M50 50Q42 44 36 48M50 55Q58 49 64 53"/>'
     f'<text x="50" y="90" font-size="12" {AR}>المجد للشهداء</text>'),
    ("blue_for_sudan", "#BlueForSudan: the world turned blue in June 2019", "الأزرق من أجل السودان", MEMORY, "Worldwide",
     '<circle cx="50" cy="40" r="28"/><path d="M50 56Q30 42 34 32Q38 24 46 28Q50 30 50 34Q50 30 54 28Q62 24 66 32Q70 42 50 56Z"/>'
     '<text x="50" y="88" font-size="10" font-family="sans-serif" text-anchor="middle" class="f">#BlueForSudan</text>'),
    ("september_2013", "The martyrs of September 2013", "شهداء سبتمبر ٢٠١٣", MEMORY, "Khartoum & across Sudan",
     '<circle cx="36" cy="22" r="6"/><circle cx="50" cy="15" r="6"/><circle cx="64" cy="22" r="6"/>'
     '<path d="M36 28L48 60M50 21V60M64 28L52 60M44 56Q36 50 40 62Q46 62 50 58Q54 62 60 62Q64 50 56 56M42 40Q36 38 34 42M58 40Q64 38 66 42"/>'
     f'<text x="50" y="86" font-size="12" {AR}>سبتمبر 2013</text>'),
    ("darfur", "Darfur: we remember", "دارفور", MEMORY, "Darfur",
     '<path d="M6 70L28 44L42 58L58 36L94 70"/>'
     '<path d="M28 26Q36 18 48 22L58 14Q62 12 62 18L58 24Q64 30 56 32Q46 36 36 32Q28 30 28 26ZM40 26Q46 16 54 14M62 18L70 16M66 16Q70 11 74 13"/>'
     f'<text x="50" y="90" font-size="15" {AR}>دارفور</text>'),
    ("old_halfa", "Old Wadi Halfa, drowned by the High Dam lake (1964)", "حلفا القديمة ١٩٦٤", MEMORY, "Wadi Halfa, Nubia",
     '<path d="M60 56V18L63 12L66 18V56M18 56L28 44L38 56M70 56L78 48L86 56"/>'
     '<path d="M4 56Q10 52 16 56T28 56T40 56T52 56T64 56T76 56T88 56T100 56M4 66Q10 62 16 66T28 66T40 66T52 66T64 66T76 66T88 66T100 66"/>'
     f'<text x="50" y="90" font-size="11" {AR}>حلفا القديمة 1964</text>'),
    ("south_sudan_2011", "9 July 2011: two countries, one heart and one Nile", "انفصال الجنوب ٢٠١١", MEMORY, "Sudan & South Sudan",
     '<path d="M50 30Q40 14 26 20Q12 28 20 44L50 72L80 44Q88 28 74 20Q60 14 50 30Z"/>'
     '<path d="M8 84Q18 78 28 84T48 84T68 84T88 84"/>'
     '<text x="50" y="98" font-size="11" font-family="sans-serif" text-anchor="middle" class="f">2011</text>'),
    ("war_2023_return", "Since 15 April 2023: the war, and the promise to return", "سنعود", MEMORY, "All of Sudan",
     '<path d="M12 62V38L32 22L52 38V62ZM26 62V48H38V62M6 62H58"/>'
     '<circle cx="74" cy="28" r="9"/><circle cx="74" cy="28" r="3"/><path d="M74 37V72M74 58H82M74 66H80"/>'
     f'<text x="50" y="90" font-size="15" {AR}>سنعود</text>'),
    ("displaced", "Everyone forced from home", "النازحون واللاجئون", MEMORY, "Inside Sudan and beyond",
     '<rect x="14" y="44" width="40" height="30" rx="4"/><path d="M28 44V38H40V44M14 56H54M6 88H94"/>'
     '<ellipse cx="66" cy="80" rx="2.6" ry="4" transform="rotate(20 66 80)"/><ellipse cx="76" cy="72" rx="2.6" ry="4" transform="rotate(20 76 72)"/><ellipse cx="72" cy="60" rx="2.6" ry="4" transform="rotate(20 72 60)"/><ellipse cx="82" cy="52" rx="2.6" ry="4" transform="rotate(20 82 52)"/><ellipse cx="78" cy="40" rx="2.6" ry="4" transform="rotate(20 78 40)"/><ellipse cx="88" cy="32" rx="2.6" ry="4" transform="rotate(20 88 32)"/>'),
    ("takaya", "The takaya kitchens and Emergency Response Rooms", "التكايا وغرف الطوارئ", MEMORY, "Across Sudan during the war",
     '<ellipse cx="50" cy="44" rx="32" ry="6"/><path d="M18 44Q20 74 50 76Q80 74 82 44M18 50H10M82 50H90M64 40L80 14"/>'
     '<path d="M40 34Q36 28 40 22M52 34Q56 28 52 20M28 81H40M46 81H56M62 81H72"/>'
     f'<text x="50" y="98" font-size="11" {AR}>التكايا</text>'),
]


def _check():
    keys = [d[0] for d in DOODLES]
    assert len(keys) == len(set(keys)), "duplicate keys"
    return len(keys)


if __name__ == "__main__":
    print(_check(), "doodles")
