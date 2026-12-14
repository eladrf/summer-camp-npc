# מעקב ראיונות למחנות הקיץ: Salesforce Nonprofit Cloud

מבחן בית של TechUnity. ניהול תוכניות בענן ללא מטרות רווח (Program Management), כ-1,500 מועמדים.

- **משימה א':** תהליך מתוזמן יומי שמאתר מועמדים שלא רואיינו ופותח משימות מעקב והסלמה.
- **משימה ב':** מסך נוכחות לרכז ביום הראיונות.
- **משימה ג':** קליטת מועמד ותיעוד החלטה בסיום המיון.

סרטון הדגמה: https://summer-camp-erd.vercel.app/video
אתר ההסבר: https://summer-camp-erd.vercel.app

## מבנה

| תיקייה | מה יש בה |
|---|---|
| `summer-camp-npc/` | פרויקט Salesforce DX: תהליכים, שדות, הגדרות, הרשאות וממשק |
| `summer-camp-npc/scripts/apex/` | נתוני דמו ובדיקת התוצאה הצפויה |
| `docs/` | מסמך העיצוב, רשימת הרכיבים לחבילה, ERD ודפי האתר |

## ענפים

כל ענף מכיל את הקבצים של משימה אחת מלוח העבודה ב-Monday, ומוזג ל-`main`.

| קבוצה | ענף |
|---|---|
| תשתית | `infra/data-model`, `infra/permission-set`, `infra/demo-data` |
| משימה א' | `task-a/follow-up-fields`, `task-a/follow-up-settings`, `task-a/daily-flow` |
| משימה ב' | `task-b/attendance-flow`, `task-b/interview-day-ui` |
| משימה ג' | `task-c/applicant-intake`, `task-c/screening-decision`, `task-c/app-and-pages` |
| נשאר בחוץ | `task-c/coordinator-dashboard` (לא מוזג, ראו מסמך העיצוב סעיף 4) |
| תיעוד | `docs/design-doc`, `docs/change-set`, `docs/erd`, `docs/public-site` |

## פריסה

```
cd summer-camp-npc
sf project deploy start --source-dir force-app
```

התהליך היומי `Interview_Follow_Up_Daily` נפרס כטיוטה ומופעל ידנית.
