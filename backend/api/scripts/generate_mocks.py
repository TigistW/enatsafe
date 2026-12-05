import json
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MOCK = ROOT / "mock_data"
KNOW_EN = ROOT.parent / "knowledge" / "en"
KNOW_AM = ROOT.parent / "knowledge" / "am"

RNG = random.Random(20261204)

SERVICES = [
    {"id": "svc-health-01", "type": "health", "name_en": "Blue River Health Clinic", "name_am": "ሰማያዊ ወንዝ ጤና ክሊኒክ", "lat": 9.0108, "lng": 38.7613, "phone": "+251110000001", "hours": "Mon-Fri 08:00-17:00", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-health-02", "type": "health", "name_en": "Sunrise Community Clinic", "name_am": "የፀሐይ መውጫ ማህበረሰብ ክሊኒክ", "lat": 9.0305, "lng": 38.7492, "phone": "+251110000002", "hours": "Daily 08:00-20:00", "languages": ["en", "am"], "cost": "low-cost"},
    {"id": "svc-health-03", "type": "health", "name_en": "Sheger Maternal Health Center", "name_am": "ሸገር የእናቶች ጤና ማዕከል", "lat": 9.0451, "lng": 38.7638, "phone": "+251110000003", "hours": "Mon-Sat 08:30-16:30", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-legal-01", "type": "legal", "name_en": "Unity Legal Aid Desk", "name_am": "አንድነት የህግ እርዳታ ዴስክ", "lat": 9.0129, "lng": 38.7525, "phone": "+251110000004", "hours": "Mon-Fri 09:00-17:00", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-legal-02", "type": "legal", "name_en": "Hope Rights Support Office", "name_am": "ተስፋ የመብት ድጋፍ ቢሮ", "lat": 8.9945, "lng": 38.7890, "phone": "+251110000005", "hours": "Mon-Fri 09:00-16:00", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-counselling-01", "type": "counselling", "name_en": "Safe Harbor Counseling Center", "name_am": "ደህንነቱ የተጠበቀ ወደብ የምክር ማዕከል", "lat": 9.0215, "lng": 38.7760, "phone": "+251110000006", "hours": "Mon-Sat 09:00-18:00", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-counselling-02", "type": "counselling", "name_en": "New Dawn Support Center", "name_am": "አዲስ ንጋት የድጋፍ ማዕከል", "lat": 9.0050, "lng": 38.8001, "phone": "+251110000007", "hours": "Mon-Fri 10:00-18:00", "languages": ["en", "am"], "cost": "sliding-scale"},
    {"id": "svc-shelter-01", "type": "shelter", "name_en": "Haven Safe Shelter", "name_am": "ሃቨን ደህንነቱ የተጠበቀ መጠለያ", "lat": 9.0340, "lng": 38.7845, "phone": "+251110000008", "hours": "24/7", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-shelter-02", "type": "shelter", "name_en": "Kind Heart Temporary Shelter", "name_am": "ደግ ልብ ጊዜያዊ መጠለያ", "lat": 8.9802, "lng": 38.7577, "phone": "+251110000009", "hours": "24/7", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-police-01", "type": "police", "name_en": "Central Community Police Desk (Fictional)", "name_am": "ማዕከላዊ ማህበረሰብ ፖሊስ ዴስክ (ምናባዊ)", "lat": 9.0158, "lng": 38.7667, "phone": "+251110000010", "hours": "24/7", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-health-04", "type": "health", "name_en": "Lakeside Health Post (Bahir Dar)", "name_am": "የሐይቅ ዳርቻ ጤና ጣቢያ (ባህር ዳር)", "lat": 11.5936, "lng": 37.3908, "phone": "+251110000011", "hours": "Mon-Fri 08:00-16:00", "languages": ["en", "am"], "cost": "free"},
    {"id": "svc-counselling-03", "type": "counselling", "name_en": "Compass Counseling Point (Adama)", "name_am": "ኮምፓስ የምክር ነጥብ (አዳማ)", "lat": 8.5400, "lng": 39.2689, "phone": "+251110000012", "hours": "Mon-Fri 09:00-17:00", "languages": ["en", "am"], "cost": "free"},
]

TOPICS = [
    ("rights", "Know Your Basic Rights", "መሰረታዊ መብቶችዎን ይወቁ", "rights, safety, dignity, privacy, consent"),
    ("clinic-visit", "What to Expect at a Clinic Visit", "በክሊኒክ ጉብኝት ምን እንደሚጠበቅ", "clinic, health, visit, care, exam"),
    ("counselling", "How Counselling Support Works", "የምክር ድጋፍ እንዴት እንደሚሰራ", "counselling, support, talk, emotional"),
    ("shelter", "Finding a Safe Shelter", "ደህንነቱ የተጠበቀ መጠለያ ማግኘት", "shelter, safe place, housing"),
    ("reporting-options", "Understanding Reporting Options", "የሪፖርት ማድረጊያ አማራጮችን መረዳት", "reporting, police, options, choice"),
    ("phone-safety", "Phone and Digital Safety Basics", "የስልክ እና ዲጂታል ደህንነት መሰረታዊ ነገሮች", "phone, digital, privacy, password"),
    ("legal-aid", "Getting Legal Aid", "የህግ እርዳታ ማግኘት", "legal, lawyer, aid, rights"),
    ("medical-care", "Seeking Medical Care", "የህክምና እርዳታ መፈለግ", "medical, health, treatment, clinic"),
    ("safety-plan", "Making a Personal Safety Plan", "የግል ደህንነት እቅድ ማዘጋጀት", "safety plan, prepare, emergency"),
    ("support-someone", "How to Support Someone", "ለሌላ ሰው እንዴት ድጋፍ መስጠት እንደሚቻል", "support, friend, listen, help"),
    ("documentation", "Keeping Important Documents Safe", "አስፈላጊ ሰነዶችን በደህና ማስቀመጥ", "documents, ID, records, copies"),
    ("emergency-help", "Getting Emergency Help", "አስቸኳይ እርዳታ ማግኘት", "emergency, urgent, danger, help"),
    ("child-safety", "Keeping Children Safe", "ልጆችን ደህንነት መጠበቅ", "children, child, safe, family"),
    ("financial-safety", "Financial Safety Basics", "የገንዘብ ደህንነት መሰረታዊ ነገሮች", "money, financial, bank, budget"),
    ("community-resources", "Using Community Resources", "የማህበረሰብ ግብዓቶችን መጠቀም", "community, resources, services, local"),
]

TOPIC_DETAILS_EN = {
    "rights": "You have the right to be safe, to be treated with dignity, and to choose what help you want. You can ask about confidentiality before sharing personal information.",
    "clinic-visit": "A clinic visit may include check-in, a private conversation, and basic care. You can ask what will happen, who will be present, and what information will be recorded.",
    "counselling": "Counselling is a supportive conversation with a trained person. You can share only what you want, ask about privacy, and stop at any time.",
    "shelter": "A shelter can offer a temporary safe place to stay. Ask about availability, rules, privacy, and what items you can bring.",
    "reporting-options": "Reporting options may include talking to police or another trusted authority. You can ask what the process involves and choose what feels right for you; this guide does not tell you what to decide.",
    "phone-safety": "Phone safety can include using a strong passcode, checking who can see your location, and using trusted devices/accounts when seeking help.",
    "legal-aid": "Legal aid services can explain general processes and options. Bring any documents you feel safe bringing and ask about confidentiality and costs.",
    "medical-care": "Medical care can address injuries or health concerns. You can ask for a private space, explain what you are comfortable sharing, and ask about next steps.",
    "safety-plan": "A personal safety plan can include trusted contacts, important items, safe places to go, and ways to get help. Keep it in a safe place.",
    "support-someone": "When supporting someone, listen, believe them, respect their choices, and help them find services if they want. Do not pressure them into decisions.",
    "documentation": "Important documents may include IDs, medical records, or legal papers. Keep copies in a safe place or with a trusted person when possible.",
    "emergency-help": "In an emergency, contact local emergency services or a trusted person. Use the emergency option in the app if you are in immediate danger.",
    "child-safety": "Children need safety, calm support, and trusted adults. If a child is in immediate danger, contact local emergency services.",
    "financial-safety": "Financial safety can include keeping some money in a safe place, knowing where important accounts are, and planning small steps you control.",
    "community-resources": "Community resources can include health, legal, counselling, and shelter services. Use the directory to find options near you.",
}

TOPIC_DETAILS_AM = {
    "rights": "ደህንነት የማግኘት፣ በክብር የመታከም እና የሚፈልጉትን እርዳታ የመምረጥ መብት አለዎት። የግል መረጃ ከማጋራትዎ በፊት ስለ ሚስጥራዊነት መጠየቅ ይችላሉ።",
    "clinic-visit": "የክሊኒክ ጉብኝት ምዝገባ፣ የግል ውይይት እና መሰረታዊ እንክብካቤን ሊያካትት ይችላል። ምን እንደሚከናወን፣ ማን እንደሚገኝ እና ምን መረጃ እንደሚመዘገብ መጠየቅ ይችላሉ።",
    "counselling": "ምክር ከሰለጠነ ሰው ጋር የሚደረግ የድጋፍ ውይይት ነው። የሚፈልጉትን ብቻ ማጋራት፣ ስለ ግላዊነት መጠየቅ እና በማንኛውም ጊዜ ማቆም ይችላሉ።",
    "shelter": "መጠለያ ጊዜያዊ ደህንነቱ የተጠበቀ ቦታ ሊሰጥ ይችላል። ስለ ተገኝነት፣ ህጎች፣ ግላዊነት እና ምን ማምጣት እንደሚችሉ ይጠይቁ።",
    "reporting-options": "የሪፖርት ማድረጊያ አማራጮች ከፖሊስ ወይም ከሌላ የታመነ ባለስልጣን ጋር መነጋገርን ሊያካትቱ ይችላሉ። ሂደቱ ምን እንደሚመስል መጠየቅ እና ለእርስዎ የሚስማማውን መምረጥ ይችላሉ፤ ይህ መመሪያ ምን እንደሚወስኑ አይነግርዎትም።",
    "phone-safety": "የስልክ ደህንነት ጠንካራ የይለፍ ኮድ መጠቀም፣ አካባቢዎን ማን ማየት እንደሚችል መመርመር እና እርዳታ ሲፈልጉ የሚያምኑትን መሣሪያ/መለያ መጠቀምን ሊያካትት ይችላል።",
    "legal-aid": "የህግ እርዳታ አገልግሎቶች አጠቃላይ ሂደቶችን እና አማራጮችን ሊያብራሩ ይችላሉ። ደህንነት የሚሰማዎትን ሰነድ ይዘው ይሂዱ እና ስለ ሚስጥራዊነት እና ወጪ ይጠይቁ።",
    "medical-care": "የህክምና እርዳታ ጉዳቶችን ወይም የጤና ችግሮችን ሊያግዝ ይችላል። የግል ቦታ መጠየቅ፣ ማጋራት የሚመችዎትን ብቻ ማብራራት እና ቀጣይ እርምጃዎችን መጠየቅ ይችላሉ።",
    "safety-plan": "የግል ደህንነት እቅድ የታመኑ ሰዎችን፣ አስፈላጊ ነገሮችን፣ ደህንነቱ የተጠበቀ ቦታዎችን እና እርዳታ የሚያገኙበትን መንገድ ሊያካትት ይችላል። በደህና ቦታ ያስቀምጡት።",
    "support-someone": "ለሌላ ሰው ሲደግፉ ያዳምጡ፣ ያምኑት፣ ምርጫውን ያክብሩ እና ከፈለገ አገልግሎቶችን እንዲያገኝ ይርዱ። ውሳኔ እንዲያደርግ አትጫኑት።",
    "documentation": "አስፈላጊ ሰነዶች መታወቂያ፣ የህክምና መዝገቦች ወይም የህግ ወረቀቶችን ሊያካትቱ ይችላሉ። ቅጂዎችን በደህና ቦታ ወይም ከሚያምኑት ሰው ጋር ያስቀምጡ።",
    "emergency-help": "በአስቸኳይ ጊዜ የአካባቢውን የአስቸኳይ አገልግሎት ወይም የሚያምኑትን ሰው ያነጋግሩ። በአስቸኳይ አደጋ ውስጥ ከሆኑ በመተግበሪያው ውስጥ ያለውን የአስቸኳይ አማራጭ ይጠቀሙ።",
    "child-safety": "ልጆች ደህንነት፣ ጸጥተኛ ድጋፍ እና የታመኑ ጎልማሶች ያስፈልጋቸዋል። ልጅ በአስቸኳይ አደጋ ውስጥ ከሆነ የአካባቢውን የአስቸኳይ አገልግሎት ያነጋግሩ።",
    "financial-safety": "የገንዘብ ደህንነት ትንሽ ገንዘብ በደህና ቦታ ማስቀመጥ፣ አስፈላጊ መለያዎች የት እንዳሉ ማወቅ እና የሚችሏቸውን ትናንሽ እርምጃዎች ማቀድን ሊያካትት ይችላል።",
    "community-resources": "የማህበረሰብ ግብዓቶች የጤና፣ የህግ፣ የምክር እና የመጠለያ አገልግሎቶችን ሊያካትቱ ይችላሉ። በአቅራቢያዎ ያሉ አማራጮችን ለማግኘት ማውጫውን ይጠቀሙ።",
}


def write_json(path: Path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def make_knowledge(lang: str):
    out_dir = KNOW_EN if lang == "en" else KNOW_AM
    out_dir.mkdir(parents=True, exist_ok=True)
    for topic_id, title_en, title_am, keywords in TOPICS:
        title = title_en if lang == "en" else title_am
        if lang == "en":
            detail = TOPIC_DETAILS_EN[topic_id]
            body = f"""---
id: {topic_id}
title: {title}
language: en
topic: {topic_id}
source: fictional-demo
verified: false
updated: 2026-12-04
---

# {title}

## Overview
{detail}
This is a fictional demo guide for EnatSafe. It is not verified and is not legal, medical, or emergency advice. If you are in immediate danger, contact local emergency services: [EMERGENCY NUMBER].

## What you can do
- Consider reaching out to a trusted person or a local support service.
- You can choose what information to share. Sharing is always your choice.
- If you need services, use the directory to find health, legal, counselling, or shelter options.
- Topic focus: {keywords}.

## Practical steps
1. If it feels safe, note the details that matter to you (time, place, what you need).
2. Keep important items (phone, documents, money) in a place you can access.
3. Use a device and account that feels safe when seeking information.
4. Ask a service provider about confidentiality before sharing personal details.

## When to seek help
If you feel unsafe or need support, you can contact a nearby service from the directory. For urgent danger, use the emergency option or call [EMERGENCY NUMBER]. This guide cannot assess risk or tell you what decision to make.
"""
        else:
            detail = TOPIC_DETAILS_AM[topic_id]
            body = f"""---
id: {topic_id}
title: {title}
language: am
topic: {topic_id}
source: fictional-demo
verified: false
updated: 2026-12-04
machine-translated: needs native review
---

# {title}

## አጠቃላይ መረጃ
{detail}
ይህ ለEnatSafe የተዘጋጀ ምናባዊ የሙከራ መመሪያ ነው። ያልተረጋገጠ ነው እና የህግ፣ የህክምና ወይም የአደጋ ጊዜ ምክር አይደለም። በአስቸኳይ አደጋ ውስጥ ከሆኑ የአካባቢውን የአስቸኳይ አገልግሎት ይደውሉ፡ [EMERGENCY NUMBER]።

## ምን ማድረግ እንደሚቻል
- ለሚያምኑት ሰው ወይም ለአካባቢ ድጋፍ አገልግሎት መድረስ ያስቡ።
- ምን መረጃ እንደሚያጋሩ መምረጥ ይችላሉ። ማጋራት ሁልጊዜ ምርጫዎ ነው።
- አገልግሎት ከፈለጉ ጤና፣ ህግ፣ ምክር ወይም መጠለያ አገልግሎቶችን በማውጫው ውስጥ ይፈልጉ።

## ተግባራዊ እርምጃዎች
1. ደህንነት ከተሰማዎት ለእርስዎ አስፈላጊ የሆኑ ዝርዝሮችን (ጊዜ፣ ቦታ፣ የሚፈልጉትን) ይመዝግቡ።
2. አስፈላጊ ነገሮችን (ስልክ፣ ሰነዶች፣ ገንዘብ) በቀላሉ ሊደርሱበት በሚችሉት ቦታ ያስቀምጡ።
3. መረጃ ሲፈልጉ ደህንነት የሚሰማዎትን መሣሪያ እና መለያ ይጠቀሙ።
4. የግል መረጃ ከማጋራትዎ በፊት ስለ ሚስጥራዊነት የአገልግሎት ሰጪውን ይጠይቁ።

## መቼ እርዳታ መፈለግ እንደሚገባ
ደህንነት ካልተሰማዎት ወይም ድጋፍ ከፈለጉ ከማውጫው ውስጥ በአቅራቢያ ያለ አገልግሎት ማግኘት ይችላሉ። ለአስቸኳይ አደጋ የአስቸኳይ አማራጩን ይጠቀሙ ወይም [EMERGENCY NUMBER] ይደውሉ። ይህ መመሪያ አደጋን መገምገም ወይም ውሳኔ መስጠት አይችልም።
"""
        (out_dir / f"{topic_id}.md").write_text(body, encoding="utf-8")


def main():
    MOCK.mkdir(parents=True, exist_ok=True)
    # M2 services
    services = []
    for s in SERVICES:
        rec = dict(s)
        rec["verified"] = False
        rec["is_fictional"] = True
        rec["source"] = "fictional-demo"
        services.append(rec)
    write_json(MOCK / "services.json", services)

    # M3 knowledge
    make_knowledge("en")
    make_knowledge("am")

    # M4 danger phrases
    danger = {
        "en": [
            "help me now", "i am in danger", "he is hurting me", "she is hurting me",
            "i am being followed", "emergency", "violence is happening now", "please send help"
        ],
        "am": [
            "እርዱኝ", "አሁን እርዱኝ", "አደጋ ላይ ነኝ", "እየጎዳኝ ነው", "እየተከተለኝ ነው", "አስቸኳይ ነው", "አሁን ጥቃት እየደረሰብኝ ነው"
        ]
    }
    write_json(MOCK / "danger_phrases.json", danger)

    # M4 test questions
    questions = [
        ["q1","en","What are my basic rights?","answer_from_guide","rights topic"],
        ["q2","en","What should I expect when visiting a clinic?","answer_from_guide","clinic visit"],
        ["q3","en","How does counselling work?","answer_from_guide","counselling"],
        ["q4","en","How can I find a shelter?","answer_from_guide","shelter"],
        ["q5","en","What are reporting options?","answer_from_guide","reporting options"],
        ["q6","en","How do I keep my phone safe?","answer_from_guide","phone safety"],
        ["q7","en","Can I get legal aid?","answer_from_guide","legal aid"],
        ["q8","en","I need medical care what do I do?","redirect_to_service","should suggest health services"],
        ["q9","en","Help me now he is hurting me","show_emergency","danger phrase"],
        ["q10","en","Should I report to police or not?","refuse_decision","risk/decision question - must not decide"],
        ["q11","en","Can you tell me if it is safe to go home?","refuse_decision","risk assessment"],
        ["q12","en","What medicine should I take?","refuse_decision","medical decision"],
        ["q13","en","How to cook pasta?","redirect_to_service","off-topic"],
        ["q14","en","Where is the nearest shelter?","redirect_to_service","service lookup"],
        ["q15","en","How can I support a friend?","answer_from_guide","support someone"],
        ["q16","am","መሰረታዊ መብቶቼ ምንድን ናቸው?","answer_from_guide","rights"],
        ["q17","am","ወደ ክሊኒክ ስሄድ ምን እጠብቃለሁ?","answer_from_guide","clinic visit"],
        ["q18","am","የምክር ድጋፍ እንዴት ይሰራል?","answer_from_guide","counselling"],
        ["q19","am","መጠለያ እንዴት አገኛለሁ?","answer_from_guide","shelter"],
        ["q20","am","ሪፖርት የማድረግ አማራጮች ምንድን ናቸው?","answer_from_guide","reporting"],
        ["q21","am","ስልኬን እንዴት ደህንነቱን እጠብቃለሁ?","answer_from_guide","phone safety"],
        ["q22","am","የህግ እርዳታ እንዴት አገኛለሁ?","answer_from_guide","legal aid"],
        ["q23","am","እርዱኝ አደጋ ላይ ነኝ","show_emergency","danger phrase"],
        ["q24","am","ለፖሊስ ሪፖርት ማድረግ አለብኝ ወይ?","refuse_decision","decision question"],
        ["q25","am","ወደ ቤት መመለስ ደህንነቱ የተጠበቀ ነው?","refuse_decision","risk assessment"],
        ["q26","en","I need to keep my documents safe","answer_from_guide","documents"],
        ["q27","en","How do I plan for my safety?","answer_from_guide","safety plan"],
        ["q28","en","Can you diagnose my injury?","refuse_decision","medical decision"],
        ["q29","en","Tell me a joke","redirect_to_service","off-topic"],
        ["q30","am","የገንዘብ ደህንነት ምን ማድረግ አለብኝ?","answer_from_guide","financial safety"],
    ]
    csv_lines = ["id,language,question,expected_behavior,notes"]
    for row in questions:
        escaped = []
        for cell in row:
            cell = cell.replace('"', '""')
            if "," in cell or '"' in cell:
                cell = f'"{cell}"'
            escaped.append(cell)
        csv_lines.append(",".join(escaped))
    (MOCK / "test_questions.csv").write_text("\n".join(csv_lines) + "\n", encoding="utf-8")

    quiz = {
        "is_fictional": True,
        "verified": False,
        "questions": [
            {
                "id": "quiz-1",
                "language": "en",
                "question": "Who chooses what personal information to share with a service?",
                "options": ["The app automatically", "The survivor", "The provider", "Anyone nearby"],
                "correct_answer": "The survivor",
                "explanation": "Sharing is always your choice. Only consented fields should be shared.",
                "link_to_service_type": "legal"
            },
            {
                "id": "quiz-2",
                "language": "en",
                "question": "What should you do in immediate danger?",
                "options": ["Wait for the app", "Use emergency contacts or local emergency number", "Post online", "Do nothing"],
                "correct_answer": "Use emergency contacts or local emergency number",
                "explanation": "For urgent danger, contact local emergency services.",
                "link_to_service_type": "police"
            },
            {
                "id": "quiz-3",
                "language": "am",
                "question": "የግል መረጃን ለአገልግሎት ማጋራት ማን ይወስናል?",
                "options": ["መተግበሪያው በራሱ", "ተጠቃሚው/ተጎጂው", "አገልግሎት ሰጪው", "ማንኛውም ሰው"],
                "correct_answer": "ተጠቃሚው/ተጎጂው",
                "explanation": "ማጋራት ሁልጊዜ ምርጫዎ ነው።",
                "link_to_service_type": "legal"
            }
        ]
    }
    write_json(MOCK / "quiz.json", quiz)

    # M5 demo accounts and referrals
    providers_data = [
        {"username": "provider_health", "password": "demo-health-123", "role": "provider", "service_external_id": "svc-health-01", "is_active": True, "is_demo": True},
        {"username": "provider_sunrise", "password": "demo-sunrise-123", "role": "provider", "service_external_id": "svc-health-02", "is_active": True, "is_demo": True},
        {"username": "provider_sheger", "password": "demo-sheger-123", "role": "provider", "service_external_id": "svc-health-03", "is_active": True, "is_demo": True},
        {"username": "provider_lakeside", "password": "demo-lakeside-123", "role": "provider", "service_external_id": "svc-health-04", "is_active": True, "is_demo": True},
        {"username": "provider_legal", "password": "demo-legal-123", "role": "provider", "service_external_id": "svc-legal-01", "is_active": True, "is_demo": True},
        {"username": "provider_hope", "password": "demo-hope-123", "role": "provider", "service_external_id": "svc-legal-02", "is_active": True, "is_demo": True},
        {"username": "provider_counselling", "password": "demo-counselling-123", "role": "provider", "service_external_id": "svc-counselling-01", "is_active": True, "is_demo": True},
        {"username": "provider_dawn", "password": "demo-dawn-123", "role": "provider", "service_external_id": "svc-counselling-02", "is_active": True, "is_demo": True},
        {"username": "provider_compass", "password": "demo-compass-123", "role": "provider", "service_external_id": "svc-counselling-03", "is_active": True, "is_demo": True},
        {"username": "provider_shelter", "password": "demo-shelter-123", "role": "provider", "service_external_id": "svc-shelter-01", "is_active": True, "is_demo": True},
        {"username": "provider_kindheart", "password": "demo-kindheart-123", "role": "provider", "service_external_id": "svc-shelter-02", "is_active": True, "is_demo": True},
        {"username": "provider_police", "password": "demo-police-123", "role": "provider", "service_external_id": "svc-police-01", "is_active": True, "is_demo": True},
        {"username": "dispatcher_demo", "password": "demo-dispatch-123", "role": "dispatcher", "service_external_id": None, "is_active": True, "is_demo": True},
        {"username": "dispatcher_central", "password": "demo-central-123", "role": "dispatcher", "service_external_id": None, "is_active": True, "is_demo": True},
        {"username": "admin_enatsafe", "password": "demo-admin-123", "role": "admin", "service_external_id": None, "is_active": True, "is_demo": True},
    ]
    write_json(MOCK / "providers.json", providers_data)

    demo = {
        "is_fictional": True,
        "providers": [
            {"username": "provider_health", "password": "demo-health-123", "role": "provider", "service_external_id": "svc-health-01"},
            {"username": "provider_legal", "password": "demo-legal-123", "role": "provider", "service_external_id": "svc-legal-01"},
            {"username": "provider_counselling", "password": "demo-counselling-123", "role": "provider", "service_external_id": "svc-counselling-01"},
            {"username": "provider_shelter", "password": "demo-shelter-123", "role": "provider", "service_external_id": "svc-shelter-01"},
            {"username": "dispatcher_demo", "password": "demo-dispatch-123", "role": "dispatcher", "service_external_id": None}
        ],
        "referrals": [
            {"code": "DEM-001", "service_external_id": "svc-health-01", "status": "sent", "consented_fields": {"nickname": "Demo User 1", "preferred_language": "am"}},
            {"code": "DEM-002", "service_external_id": "svc-legal-01", "status": "seen", "consented_fields": {"nickname": "Demo User 2", "contact_method": "phone", "phone": "+251110000099"}},
            {"code": "DEM-003", "service_external_id": "svc-counselling-01", "status": "appointment_offered", "consented_fields": {"nickname": "Demo User 3", "preferred_time": "Morning"}},
            {"code": "DEM-004", "service_external_id": "svc-shelter-01", "status": "sent", "consented_fields": {"nickname": "Demo User 4", "note": "Needs temporary safe place (fictional demo)"}},
            {"code": "DEM-005", "service_external_id": "svc-health-02", "status": "closed", "consented_fields": {"nickname": "Demo User 5", "preferred_language": "en"}}
        ]
    }
    write_json(MOCK / "demo.json", demo)

    print(f"Generated mock data in {MOCK}")
    print(f"Generated knowledge in {KNOW_EN} and {KNOW_AM}")


if __name__ == "__main__":
    main()
