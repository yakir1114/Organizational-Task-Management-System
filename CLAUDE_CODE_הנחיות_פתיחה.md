# הנחיות פתיחה ל-Claude Code — מערכת ניהול משימות ארגונית

> מסמך זה מיועד להימסר ל-Claude Code כנקודת פתיחה לבניית הפרויקט.
> לצדו: `מסמך_תכנון_מערכת_ניהול_משימות.md` (התכנון המלא) ו-`schema.sql` (הסכמה).

---

## מה בונים

מערכת web לניהול משימות ארגוני, מבוססת היררכיה (עץ של אנשים). מנהלים יוצרים, מקצים ומנטרים משימות לכפופים, עם תצוגת עץ ויזואלית, הרשאות הנגזרות מההיררכיה, ו-audit מלא.

## סטאק

- **Monorepo** (pnpm workspaces): `apps/api`, `apps/web`, `packages/shared`.
- **Backend:** NestJS (TypeScript).
- **DB:** PostgreSQL. ORM לבחירה (TypeORM או Prisma) — המלצה: Prisma לפשטות, או TypeORM אם מעדיפים אינטגרציה הדוקה עם NestJS.
- **Frontend:** React + Vite, עם תמיכת **RTL מלאה** (עברית). ספריית רכיבים עם RTL (למשל MUI).
- **Auth:** username + password, JWT. מודול מבודד (`modules/auth`) עם `strategies/` כנקודת הרחבה ל-SSO/MFA בעתיד.

## עקרון-על

**פשטות.** MVP נקי. לא להוסיף שכבות/הפשטות שלא נדרשות. כל הרחבה עתידית (SSO, multi-tenant, כמה מנהלים, התראות) מקבלת רק "וו" ולא מימוש.

---

## כללי ליבה שאסור לפספס

1. **היררכיה = עץ.** מנהל אחד לעובד, נאכף ב-`UNIQUE(subordinate_id)` ב-`management_edges`. כל גישה להיררכיה עוברת דרך `HierarchyService` יחיד (לא שאילתות ישירות מפוזרות). מימוש ב-Recursive CTE.
2. **משימות שייכות לאדם** (assignee), לא לצומת. assignee יחיד. בלי תתי-משימות. סטטוסים = enum קבוע.
3. **הרשאות — שלוש עדשות:**
   - `role`: `super_admin`/`admin` = גישה מלאה; `standard` כפוף לעדשות הבאות.
   - בעלות: ה-assignee מנהל ומעדכן סטטוס.
   - scope: "לנהל" = עצמי + כל תת-העץ מתחתיי. 2 רמות מעליי = צפייה. צד/חוץ = אין גישה.
   - אכיפה ב-`guards` + `HierarchyService`.
4. **הקצאה עקיפה:** ליעד מחוץ לתחום → בקשה שמאשר המנהל **הישיר** של היעד (אחד מספיק). היוצר נרשם; אחרי אישור הוא **צופה בלבד**.
5. **העברת משימות:** יוזם בוחר משימות → המקבל מאשר → ההעברה מתבצעת.
6. **audit:** append-only, דרך interceptor מרכזי. צפייה ל-admin+ בלבד.
7. **super_admin** נזרע ב-seed התחלתי; הוא מקים/מוחק אדמינים.

---

## סדר בנייה מומלץ (אבני דרך)

1. **תשתית:** monorepo, docker-compose ל-PostgreSQL, `packages/shared` (enums/types), הגדרת NestJS + ORM + migrations מ-`schema.sql`.
2. **Auth + Users:** רישום/התחברות (JWT), seed ל-super_admin, CRUD משתמשים (admin), השבתה.
3. **Hierarchy:** `HierarchyService` (subtree, ancestors, isInSubtree), ניהול קשרים (admin), guards של scope.
4. **Tasks + Comments:** CRUD, שינוי סטטוס לפי הרשאות, תגובות.
5. **Assignment requests + Transfers:** זרימות בקשה→אישור.
6. **Audit interceptor:** רישום אוטומטי של כל הפעולות.
7. **Frontend:** התחברות, תצוגת עץ אינטראקטיבית (expand/collapse), כרטיסי משימות, ספירות/צבעי סטטוס, זרימות הבקשות.

## בדיקות קבלה ל-POC

1,000 עובדים / 100 משימות; שאילתות ההיררכיה וההרשאות נשארות מהירות. ודא אינדקסים על מפתחות זרים ועל `management_edges`.
