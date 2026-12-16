import subprocess
from pathlib import Path
from PIL import Image

CHROME_PATH = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

COMMON_CSS = """
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: 100%; height: 100%; overflow: hidden;
    font-family: "Segoe UI", "Tahoma", system-ui, sans-serif;
    background: radial-gradient(circle at 22% 14%, #163973 0%, #091B3A 46%, #040B18 100%);
    color: #ffffff;
  }
  .stage {
    width: 100%; height: 100%;
    display: flex; flex-direction: column; align-items: center;
    justify-content: space-between;
    padding: var(--pad-top) var(--pad-x) 0 var(--pad-x);
    position: relative;
  }
  .glow-top {
    position: absolute; top: -180px; left: 50%; transform: translateX(-50%);
    width: 900px; height: 500px; border-radius: 50%;
    background: radial-gradient(circle, rgba(229,193,88,0.16) 0%, transparent 70%);
    pointer-events: none;
  }
  .headline-wrap {
    text-align: center; z-index: 2; max-width: 92%;
  }
  .eyebrow {
    display: inline-block;
    font-size: var(--eyebrow-size); font-weight: 700;
    color: #E8C45B;
    border: 1px solid rgba(232,196,91,0.35);
    background: rgba(232,196,91,0.10);
    padding: 10px 26px; border-radius: 999px;
    margin-bottom: 22px;
  }
  h1 {
    font-size: var(--h1-size); line-height: 1.24; font-weight: 800;
    color: #FFFFFF; margin-bottom: 16px;
  }
  .subhead {
    font-size: var(--sub-size); line-height: 1.45;
    color: #BCCBE3; font-weight: 500;
  }

  /* Silver Titanium Hardware Frame */
  .device-wrap {
    z-index: 2;
    width: var(--dev-w); height: var(--dev-h);
    border-radius: var(--dev-r) var(--dev-r) 0 0;
    padding: var(--bezel);
    padding-bottom: 0;
    background: linear-gradient(145deg, #F5F7FA 0%, #C6CCD4 28%, #EAECEF 58%, #9AA3B0 100%);
    box-shadow:
      0 -12px 60px rgba(0,0,0,0.65),
      0 0 0 2px rgba(255,255,255,0.45) inset;
    position: relative;
  }
  .device-screen {
    width: 100%; height: 100%;
    border-radius: calc(var(--dev-r) - var(--bezel)) calc(var(--dev-r) - var(--bezel)) 0 0;
    background: linear-gradient(180deg, #0C2047 0%, #061124 100%);
    overflow: hidden;
    position: relative;
    border: 4px solid #0B0E14;
    border-bottom: none;
    padding: var(--screen-pad);
    display: flex; flex-direction: column; gap: var(--gap);
  }
  .tab-bar {
    display: flex; justify-content: space-around; align-items: center;
    padding: 18px 14px;
    background: rgba(11, 25, 53, 0.94);
    border: 1px solid rgba(232,196,91,0.22);
    border-radius: 26px;
    margin-top: 8px;
  }
  .tab-item { font-size: var(--sm-size); font-weight: 700; color: #8BA0C2; }
  .tab-item.active { color: #E8C45B; font-weight: 900; }
  .dynamic-island {
    width: var(--di-w); height: var(--di-h);
    background: #000000;
    border-radius: 999px;
    margin: 4px auto 14px auto;
    box-shadow: 0 2px 10px rgba(0,0,0,0.6);
    display: flex; align-items: center; justify-content: space-between;
    padding: 0 18px;
  }
  .di-dot { width: 14px; height: 14px; border-radius: 50%; background: #141B29; border: 1px solid #22304D; }

  .statusbar {
    display: flex; justify-content: space-between; align-items: center;
    font-size: var(--sb-size); font-weight: 700; color: #E2EAF6;
    padding: 0 12px 6px;
  }
  .app-nav {
    display: flex; justify-content: space-between; align-items: center;
    padding: 4px 6px 8px;
  }
  .app-nav-title { font-size: var(--nav-size); font-weight: 800; color: #fff; }
  .pill {
    background: rgba(255,255,255,0.08);
    border: 1px solid rgba(232,196,91,0.32);
    border-radius: 999px;
    padding: 8px 18px; font-size: var(--sm-size); font-weight: 700; color: #E8C45B;
  }
  .card {
    background: rgba(17, 40, 82, 0.85);
    border: 1.5px solid rgba(232, 196, 91, 0.25);
    border-radius: 30px;
    padding: var(--card-pad);
  }
  .card-title {
    font-size: var(--ct-size); font-weight: 800; color: #FFFFFF; margin-bottom: 14px;
    display: flex; justify-content: space-between; align-items: center;
  }
  .gold { color: #E8C45B; }
  .muted { color: #B8C7E0; }
  .green { color: #3ED091; }
  .chip-row { display: flex; gap: 12px; flex-wrap: wrap; margin-bottom: 18px; }
  .chip {
    padding: 12px 22px; border-radius: 999px; font-size: var(--sm-size); font-weight: 700;
    background: rgba(255,255,255,0.07); color: #E6EEF9; border: 1px solid rgba(255,255,255,0.12);
  }
  .chip.active { background: #E8C45B; color: #081223; border-color: #E8C45B; }
  .bar-bg { width: 100%; height: 14px; border-radius: 999px; background: rgba(255,255,255,0.12); overflow: hidden; }
  .bar-fill { height: 100%; border-radius: 999px; background: linear-gradient(90deg, #D2A83C, #F4D87F); }
  .btn-gold {
    width: 100%; text-align: center; padding: 18px; border-radius: 18px;
    background: #E8C45B; color: #071122; font-size: var(--ct-size); font-weight: 800;
  }
  .todo-row {
    display: flex; align-items: center; gap: 14px; padding: 12px 0;
    font-size: var(--body-size); border-bottom: 1px solid rgba(255,255,255,0.07);
  }
  .todo-row:last-child { border-bottom: none; }
  .check {
    width: 30px; height: 30px; border-radius: 50%; display: flex; align-items: center; justify-content: center;
    font-size: 18px; font-weight: 900; flex-shrink: 0;
  }
  .check.done { background: #3ED091; color: #051610; }
  .check.open { border: 2.5px solid #E8C45B; }
  .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
  .mini-card {
    background: rgba(24, 54, 108, 0.72); border: 1.5px solid rgba(232,196,91,0.22);
    border-radius: 24px; padding: 20px;
  }
  .mini-card.active { background: #E8C45B; color: #071122; }
"""

IPHONE_VARS = """
  :root {
    --pad-top: 110px; --pad-x: 68px;
    --eyebrow-size: 28px; --h1-size: 74px; --sub-size: 34px;
    --dev-w: 1030px; --dev-h: 2030px; --dev-r: 138px; --bezel: 24px;
    --screen-pad: 32px 34px; --gap: 22px;
    --di-w: 256px; --di-h: 64px;
    --sb-size: 26px; --nav-size: 40px; --ct-size: 31px; --body-size: 28px; --sm-size: 24px;
    --card-pad: 26px;
  }
"""

IPAD_VARS = """
  :root {
    --pad-top: 90px; --pad-x: 110px;
    --eyebrow-size: 32px; --h1-size: 82px; --sub-size: 38px;
    --dev-w: 1680px; --dev-h: 1990px; --dev-r: 86px; --bezel: 26px;
    --screen-pad: 38px 54px; --gap: 26px;
    --di-w: 0px; --di-h: 0px;
    --sb-size: 28px; --nav-size: 44px; --ct-size: 34px; --body-size: 30px; --sm-size: 26px;
    --card-pad: 32px;
  }
  .dynamic-island { display: none; }
"""

SCREENS = [
    {
        "id": "01",
        "eyebrow": "مدار • التنظيم والمزاج اليومي",
        "title": "ابدأ يومك بوضوح\nورؤية متكاملة لطاقتك",
        "sub": "متابعة المزاج، أهم 3 أولويات، ورسوم بيانية أسبوعية في مكان واحد",
        "nav": "اليوم",
        "badge": "سلسلة 12 يوم",
        "body": """
          <div class="card">
            <div class="card-title"><span>مؤشر المزاج والطاقة</span><span class="gold">84%</span></div>
            <div class="chip-row">
              <div class="chip active">صفاء وهدوء</div>
              <div class="chip">حماس وتركيز</div>
              <div class="chip">متوازن</div>
            </div>
            <div class="bar-bg" style="margin-bottom:18px;"><div class="bar-fill" style="width:84%;"></div></div>
            <div class="btn-gold">تسجيل حالة اليوم وتحديث الويدجت</div>
          </div>

          <div class="card">
            <div class="card-title"><span>أهم أولويات اليوم</span><span class="gold">2/3</span></div>
            <div class="todo-row"><div class="check done">✓</div><span>مراجعة خطة العمل الأسبوعية</span></div>
            <div class="todo-row"><div class="check done">✓</div><span>جلسة تركيز عميق 25 دقيقة</span></div>
            <div class="todo-row"><div class="check open"></div><span>قراءة 15 صفحة قبل النوم</span></div>
          </div>

          <div class="card">
            <div class="card-title"><span>منحنى الطاقة الأسبوعي</span><span class="muted">آخر 7 أيام</span></div>
            <svg viewBox="0 0 600 180" style="width:100%; height:170px; overflow:visible;">
              <defs>
                <linearGradient id="areaG" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stop-color="#E8C45B" stop-opacity="0.45"/>
                  <stop offset="100%" stop-color="#E8C45B" stop-opacity="0.02"/>
                </linearGradient>
              </defs>
              <path d="M 20 130 L 110 105 L 200 115 L 295 75 L 390 85 L 485 52 L 580 38 L 580 165 L 20 165 Z" fill="url(#areaG)"/>
              <polyline fill="none" stroke="#E8C45B" stroke-width="5" points="20,130 110,105 200,115 295,75 390,85 485,52 580,38"/>
              <circle cx="295" cy="75" r="7" fill="#fff"/>
              <circle cx="485" cy="52" r="7" fill="#fff"/>
              <circle cx="580" cy="38" r="9" fill="#E8C45B" stroke="#fff" stroke-width="3"/>
            </svg>
          </div>
        """
    },
    {
        "id": "02",
        "eyebrow": "تكامل أصلي مع iOS و iPadOS",
        "title": "ويدجت شاشة القفل\nوالأنشطة الحية الفورية",
        "sub": "تابع مؤشر طاقتك ومؤقت التركيز مباشرة من الشاشة الرئيسية و Dynamic Island",
        "nav": "الشاشة والويدجت",
        "badge": "تحديث تلقائي",
        "body": """
          <div class="card" style="background:#050D1D; border-color: rgba(232,196,91,0.55);">
            <div class="card-title"><span class="gold">Dynamic Island • نشاط حي نشط</span><span style="font-variant-numeric:tabular-nums;">24:18</span></div>
            <div style="font-size:var(--body-size); margin-bottom:14px;">جلسة عمل عميق — مراجعة المشروع</div>
            <div class="bar-bg"><div class="bar-fill" style="width:68%;"></div></div>
          </div>

          <div class="card">
            <div class="card-title"><span class="gold">ويدجت مدار — الشاشة الرئيسية</span><span class="muted">متوسط</span></div>
            <div style="display:flex; justify-content:space-between; align-items:center; gap:24px;">
              <div style="flex:1;">
                <div style="font-size:var(--ct-size); font-weight:800; margin-bottom:10px;">إنجاز المهمة الأهم خلال الصباح</div>
                <div class="muted" style="font-size:var(--sm-size); line-height:1.5;">خطوة صغيرة ثابتة كل يوم تصنع فارقاً هادئاً في نهاية الأسبوع.</div>
              </div>
              <div style="width:130px; height:130px; border-radius:50%; border:12px solid #E8C45B; display:flex; flex-direction:column; align-items:center; justify-content:center; flex-shrink:0;">
                <div style="font-size:34px; font-weight:900;">84%</div>
                <div class="gold" style="font-size:18px; font-weight:700;">صفاء</div>
              </div>
            </div>
          </div>

          <div class="grid-2">
            <div class="mini-card">
              <div class="gold" style="font-size:var(--sm-size); font-weight:800; margin-bottom:12px;">ويدجت شاشة القفل</div>
              <div style="font-size:var(--ct-size); font-weight:900;">84% طاقة</div>
              <div class="muted" style="font-size:var(--sm-size); margin-top:8px;">2 من 3 أولويات</div>
            </div>
            <div class="mini-card">
              <div class="gold" style="font-size:var(--sm-size); font-weight:800; margin-bottom:12px;">روتين الصباح</div>
              <div style="font-size:var(--ct-size); font-weight:900;">3 دقائق</div>
              <div class="green" style="font-size:var(--sm-size); margin-top:8px;">مكتمل اليوم ✓</div>
            </div>
          </div>
        """
    },
    {
        "id": "03",
        "eyebrow": "تركيز عميق وتهدئة فورية",
        "title": "مؤقت التركيز العميق\nوجلسات التنفس الموجهة",
        "sub": "تمارين تنفس 4-7-8 متزامنة مع اهتزازات الآيفون الدقيقة بدون تشتيت",
        "nav": "التركيز والهدوء",
        "badge": "CoreHaptics",
        "body": """
          <div class="card" style="text-align:center; padding-top:40px; padding-bottom:40px;">
            <div class="muted" style="font-size:var(--sm-size); margin-bottom:24px;">مؤقت التركيز العميق • 25 دقيقة</div>
            <div style="width:320px; height:320px; margin:0 auto 28px; border-radius:50%; border:20px solid rgba(255,255,255,0.08); box-shadow: 0 0 0 8px rgba(232,196,91,0.35), inset 0 0 40px rgba(232,196,91,0.12); display:flex; flex-direction:column; align-items:center; justify-content:center;">
              <div style="font-size:78px; font-weight:900; font-variant-numeric:tabular-nums;">24:50</div>
              <div class="gold" style="font-size:var(--body-size); font-weight:700; margin-top:6px;">التركيز نشط</div>
            </div>
            <div class="chip-row" style="justify-content:center; margin-bottom:24px;">
              <div class="chip">15 د</div>
              <div class="chip active">25 د</div>
              <div class="chip">45 د</div>
              <div class="chip">60 د</div>
            </div>
            <div class="btn-gold">إدارة الجلسة على Dynamic Island</div>
          </div>

          <div class="card">
            <div class="card-title"><span>تنفس 4-7-8 بالاهتزاز الهادئ</span><span class="gold">شهيق • 4 ثوانٍ</span></div>
            <div class="muted" style="font-size:var(--sm-size); line-height:1.5;">توجيه لمسي ناعم عند كل مرحلة شهيق وزفير ليساعدك على الاسترخاء خلال دقيقة واحدة.</div>
          </div>
          <div class="grid-2">
            <div class="mini-card">
              <div class="gold" style="font-size:var(--sm-size); font-weight:800;">دورات اليوم</div>
              <div style="font-size:var(--ct-size); font-weight:900; margin-top:6px;">6 جلسات</div>
            </div>
            <div class="mini-card">
              <div class="gold" style="font-size:var(--sm-size); font-weight:800;">وقت التركيز</div>
              <div style="font-size:var(--ct-size); font-weight:900; margin-top:6px;">75 دقيقة</div>
            </div>
          </div>
        """
    },
    {
        "id": "04",
        "eyebrow": "بيئة صوتية هادئة أثناء العمل والنوم",
        "title": "أصوات محيطة بالخلفية\nوكبسولة صوتية يومية",
        "sub": "استمر في الاستماع حتى مع قفل الشاشة، مع مؤقت إيقاف تلقائي وملخص صوتي عربي",
        "nav": "الصوتيات الهادئة",
        "badge": "مؤقت 30 د",
        "body": """
          <div class="grid-2">
            <div class="mini-card active">
              <div style="font-size:var(--ct-size); font-weight:900; margin-bottom:8px;">مطر هادئ</div>
              <div style="font-size:var(--sm-size); opacity:0.85;">قيد التشغيل الآن</div>
            </div>
            <div class="mini-card">
              <div style="font-size:var(--ct-size); font-weight:800; margin-bottom:8px;">أمواج البحر</div>
              <div class="muted" style="font-size:var(--sm-size);">مدّ وجزر متوازن</div>
            </div>
            <div class="mini-card">
              <div style="font-size:var(--ct-size); font-weight:800; margin-bottom:8px;">نسيم الليل</div>
              <div class="muted" style="font-size:var(--sm-size);">للقراءة والنوم</div>
            </div>
            <div class="mini-card">
              <div style="font-size:var(--ct-size); font-weight:800; margin-bottom:8px;">دفء المدفأة</div>
              <div class="muted" style="font-size:var(--sm-size);">هدوء واسترخاء</div>
            </div>
          </div>

          <div class="card">
            <div class="card-title"><span class="gold">كبسولة الصوت اليومية (دقيقة واحدة)</span></div>
            <div style="font-size:var(--body-size); line-height:1.65; margin-bottom:20px;">
              «أهلاً بك في كبسولة مدار. حالتك المسجلة اليوم: صفاء وهدوء. أهم أولوية تستحق تركيزك الآن هي إنجاز مشروعك الرئيسي خلال الصباح.»
            </div>
            <div class="btn-gold">استماع للكبسولة بالصوت العربي</div>
          </div>
        """
    },
    {
        "id": "05",
        "eyebrow": "خصوصية مطلقة على جهازك",
        "title": "مفكرتك بقفل Face ID\nوإملاء صوتي عربي",
        "sub": "حوّل أفكارك الصوتية إلى نصوص منظمة وصدّر تقاريرك الشهرية بصيغة PDF",
        "nav": "المفكرة الآمنة",
        "badge": "Face ID مفعّل",
        "body": """
          <div class="card">
            <div class="card-title"><span class="gold">سؤال التأمل اليومي</span><span class="muted">محفوظ محلياً</span></div>
            <div style="font-size:var(--body-size); font-weight:700; margin-bottom:14px;">ما الإنجاز الصغير الذي تفخر به اليوم؟</div>
            <div style="background:rgba(255,255,255,0.06); border-radius:18px; padding:20px; font-size:var(--body-size); line-height:1.6; color:#E7EFFB; margin-bottom:18px;">
              أنهيت جميع مهام الصباح قبل الظهيرة دون تشتيت الهاتف، وخصصت وقتاً هادئاً للمشي المسائي مما رفع جودة تركيزي طوال اليوم.
            </div>
            <div class="grid-2">
              <div style="background:rgba(255,255,255,0.09); border-radius:14px; padding:14px; text-align:center; font-size:var(--sm-size); font-weight:700; color:#E8C45B;">إملاء صوتي عربي</div>
              <div class="btn-gold" style="padding:14px; font-size:var(--sm-size);">حفظ التدوينة</div>
            </div>
          </div>

          <div class="card">
            <div class="card-title"><span>التقرير الشهري بصيغة PDF</span><span class="gold">جاهز للمشاركة</span></div>
            <div class="muted" style="font-size:var(--sm-size); line-height:1.55;">ملخص شامل لمتوسط طاقتك، استمرارية عاداتك اليومية، وأهم تدوينات الشهر في ملف واحد أنيق.</div>
          </div>
          <div class="card">
            <div class="card-title"><span>أرشيف المفكرة (14 تدوينة)</span><span class="green">محمي محلياً</span></div>
            <div class="muted" style="font-size:var(--sm-size); line-height:1.5;">تُحفظ جميع تدويناتك على جهازك فقط عبر SwiftData ولا تغادر هاتفك أبداً.</div>
          </div>
        """
    },
    {
        "id": "06",
        "eyebrow": "أسلوب التفكير واتخاذ القرار",
        "title": "تحليل نمط الشخصية\nوبوصلة القرار الواعي",
        "sub": "افهم إيقاع عملك، طوّر أسلوب تواصلك مع الآخرين، وقيّم قراراتك بوضوح",
        "nav": "الشخصية والقرار",
        "badge": "16 نمطاً",
        "body": """
          <div class="card">
            <div class="card-title"><span class="gold">INTJ — المخطط الاستراتيجي</span><span class="muted">نتيجتك الحالية</span></div>
            <div style="font-size:var(--body-size); line-height:1.6; margin-bottom:14px;">
              <strong class="gold">إيقاع العمل:</strong> تبدع في الجلسات العميقة الصامتة وبناء الخطط واضحة الأهداف.
            </div>
            <div style="font-size:var(--body-size); line-height:1.6;">
              <strong class="gold">دليل التواصل:</strong> الاختصار المنطقي وطرح الهدف مباشرة يضاعف تفاهمك مع الفريق.
            </div>
          </div>

          <div class="card">
            <div class="card-title"><span>بوصلة القرار الموضوعية</span><span class="gold">88% جاهزية</span></div>
            <div class="muted" style="font-size:var(--sm-size); margin-bottom:10px;">وضوح المعطيات • الأثر المستقبلي • القيم</div>
            <div class="bar-bg" style="margin-bottom:16px;"><div class="bar-fill" style="width:88%;"></div></div>
            <div style="font-size:var(--body-size); color:#3ED091; font-weight:700;">قرار قوي ومتوازن يستحق البدء بخطة عملية.</div>
          </div>

          <div class="card">
            <div class="card-title"><span>3 ثيمات فاخرة متكيفة تلقائياً</span></div>
            <div class="chip-row" style="margin-bottom:0;">
              <div class="chip active">الأزرق الملكي</div>
              <div class="chip">الأزرق النهاري</div>
              <div class="chip">الأوبسيديان الذهبي</div>
            </div>
          </div>
        """
    }
]

def build_html(screen, vars_css):
    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<style>
{COMMON_CSS}
{vars_css}
</style>
</head>
<body>
  <div class="stage">
    <div class="glow-top"></div>
    <div class="headline-wrap">
      <div class="eyebrow">{screen['eyebrow']}</div>
      <h1>{screen['title'].replace(chr(10), '<br/>')}</h1>
      <div class="subhead">{screen['sub']}</div>
    </div>
    <div class="device-wrap">
      <div class="device-screen">
        <div class="dynamic-island"><div class="di-dot"></div><div class="di-dot"></div></div>
        <div class="statusbar">
          <span>9:41</span>
          <span>5G • 100%</span>
        </div>
        <div class="app-nav">
          <div class="app-nav-title">{screen['nav']}</div>
          <div class="pill">{screen['badge']}</div>
        </div>
        {screen['body']}
        <div class="tab-bar">
          <div class="tab-item {'active' if screen['id'] in ['01','02'] else ''}">اليوم</div>
          <div class="tab-item {'active' if screen['id'] in ['03','04'] else ''}">التركيز</div>
          <div class="tab-item {'active' if screen['id'] == '05' else ''}">المفكرة</div>
          <div class="tab-item {'active' if screen['id'] == '06' else ''}">الشخصية</div>
          <div class="tab-item">الإعدادات</div>
        </div>
      </div>
    </div>
  </div>
</body>
</html>"""

def build_paywall_review_html():
    return f"""<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<style>
{COMMON_CSS}
{IPHONE_VARS}
</style>
</head>
<body>
  <div class="stage">
    <div class="glow-top"></div>
    <div class="headline-wrap">
      <div class="eyebrow">Madar Pro • اشتراك التطوير والتركيز</div>
      <h1>افتح القدرات الكاملة<br/>في مدار برو</h1>
      <div class="subhead">جميع الأصوات المحيطة، الإملاء العربي غير المحدود، وتقارير PDF</div>
    </div>
    <div class="device-wrap">
      <div class="device-screen">
        <div class="dynamic-island"><div class="di-dot"></div><div class="di-dot"></div></div>
        <div class="statusbar"><span>9:41</span><span>App Store</span></div>
        <div class="card" style="text-align:center;">
          <div class="gold" style="font-size:44px; font-weight:900; margin-bottom:10px;">مدار برو — Madar Pro</div>
          <div class="muted" style="font-size:var(--sm-size);">افتح التجربة الكاملة للتركيز والأصوات والمفكرة</div>
        </div>
        <div class="card">
          <div class="todo-row"><div class="check done">✓</div><span>مكتبة الأصوات المحيطة الكاملة (6 بيئات)</span></div>
          <div class="todo-row"><div class="check done">✓</div><span>إملاء صوتي عربي غير محدود في المفكرة</span></div>
          <div class="todo-row"><div class="check done">✓</div><span>تصدير تقارير المزاج والعادات بصيغة PDF</span></div>
          <div class="todo-row"><div class="check done">✓</div><span>دعم استمرار التحديثات والويدجت المتقدم</span></div>
        </div>
        <div class="mini-card active" style="display:flex; justify-content:space-between; align-items:center;">
          <div>
            <div style="font-size:var(--ct-size); font-weight:900;">مدار برو السنوي (Annual)</div>
            <div style="font-size:var(--sm-size); opacity:0.85;">وفر 50% مقارنة بالاشتراك الشهري</div>
          </div>
          <div style="font-size:38px; font-weight:900;">$29.99</div>
        </div>
        <div class="mini-card" style="display:flex; justify-content:space-between; align-items:center;">
          <div>
            <div style="font-size:var(--ct-size); font-weight:800;">مدار برو الشهري (Monthly)</div>
            <div class="muted" style="font-size:var(--sm-size);">تجديد شهري مرن عبر Apple ID</div>
          </div>
          <div class="gold" style="font-size:36px; font-weight:900;">$4.99</div>
        </div>
        <div style="text-align:center; font-size:22px; color:#A8BAD6; padding:6px 12px; line-height:1.5;">
          استعادة المشتريات • شروط الاستخدام • سياسة الخصوصية<br/>
          يتجدد تلقائياً عبر حساب Apple ID ما لم يُلغَ قبل 24 ساعة من التجديد.
        </div>
      </div>
    </div>
  </div>
</body>
</html>"""

def render_png(html_content: str, html_path: Path, png_path: Path, width: int, height: int):
    html_path.parent.mkdir(parents=True, exist_ok=True)
    png_path.parent.mkdir(parents=True, exist_ok=True)
    html_path.write_text(html_content, encoding="utf-8")
    subprocess.run(
        [
            CHROME_PATH,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--force-device-scale-factor=1",
            f"--window-size={width},{height}",
            f"--screenshot={png_path}",
            html_path.as_uri(),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    img = Image.open(png_path).convert("RGB")
    img.save(png_path, format="PNG", optimize=True)
    assert img.size == (width, height), f"Expected {(width, height)}, got {img.size}"

def main():
    root = Path(__file__).resolve().parent.parent
    work = root / "store-assets" / "work"
    iphone_dir = root / "store-assets" / "iphone-67"
    ipad_dir = root / "store-assets" / "ipad-13"
    review_dir = root / "store-assets" / "review"

    for s in SCREENS:
        render_png(build_html(s, IPHONE_VARS), work / f"iphone_{s['id']}.html", iphone_dir / f"madar_iphone_{s['id']}.png", 1290, 2796)
        render_png(build_html(s, IPAD_VARS), work / f"ipad_{s['id']}.html", ipad_dir / f"madar_ipad_{s['id']}.png", 2048, 2732)
        print(f"Rendered screen {s['id']} for iPhone 6.7 (1290x2796) & iPad 13 (2048x2732)")

    render_png(build_paywall_review_html(), work / "paywall_review.html", review_dir / "paywall_review_1290x2796.png", 1290, 2796)
    print("Rendered paywall_review_1290x2796.png")

if __name__ == "__main__":
    main()
