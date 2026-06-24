-- =====================================================================
--  מערכת ניהול משימות ארגונית — סכמת PostgreSQL התחלתית (MVP)
--  Organizational Task Management System — Initial Schema
--
--  הערות:
--   * זו נקודת פתיחה ל-Claude Code. הוא יתרגם אותה ל-entities/migrations
--     של NestJS (TypeORM/Prisma — לבחירה בשלב הבא).
--   * כל המזהים הם UUID. כל הזמנים ב-timestamptz (UTC).
--   * ההיררכיה: עץ (מנהל אחד לעובד) הנאכף ב-UNIQUE על subordinate_id.
--     הסרת ה-UNIQUE בעתיד = מעבר לכמה מנהלים, בלי שינוי סכמה.
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";  -- gen_random_uuid()

-- ---------- enums ----------
CREATE TYPE user_role     AS ENUM ('super_admin', 'admin', 'standard');
CREATE TYPE task_status   AS ENUM ('open', 'in_progress', 'taken', 'completed', 'hidden', 'cancelled');
CREATE TYPE task_priority AS ENUM ('low', 'medium', 'high');
CREATE TYPE request_status AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE transfer_status AS ENUM ('pending', 'accepted', 'rejected');

-- ---------- users ----------
CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username      TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,                 -- לעולם לא סיסמה גלויה
    full_name     TEXT NOT NULL,
    job_title     TEXT,                           -- טקסט חופשי ב-MVP
    role          user_role NOT NULL DEFAULT 'standard',
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,  -- השבתה במקום מחיקה
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------- management_edges (ההיררכיה) ----------
-- כל שורה: manager_id מנהל את subordinate_id.
-- ה-UNIQUE על subordinate_id אוכף "מנהל אחד" => עץ.
CREATE TABLE management_edges (
    manager_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    subordinate_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (manager_id, subordinate_id),
    CONSTRAINT uq_one_manager_per_subordinate UNIQUE (subordinate_id),  -- הסר בעתיד לכמה מנהלים
    CONSTRAINT chk_no_self_management CHECK (manager_id <> subordinate_id)
);
CREATE INDEX idx_edges_manager     ON management_edges(manager_id);
CREATE INDEX idx_edges_subordinate ON management_edges(subordinate_id);

-- ---------- tasks ----------
CREATE TABLE tasks (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title       TEXT NOT NULL,
    description TEXT,
    creator_id  UUID NOT NULL REFERENCES users(id),
    assignee_id UUID NOT NULL REFERENCES users(id),   -- assignee יחיד
    status      task_status   NOT NULL DEFAULT 'open',
    priority    task_priority NOT NULL DEFAULT 'medium',
    due_date    DATE,                                  -- אופציונלי
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_tasks_assignee ON tasks(assignee_id);
CREATE INDEX idx_tasks_creator  ON tasks(creator_id);
CREATE INDEX idx_tasks_status   ON tasks(status);

-- ---------- comments ----------
CREATE TABLE comments (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_id    UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    author_id  UUID NOT NULL REFERENCES users(id),
    body       TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_comments_task ON comments(task_id);

-- ---------- assignment_requests (בקשת הקצאה עקיפה) ----------
-- מכילה את פרטי המשימה המוצעת; משימה אמיתית נוצרת רק באישור.
CREATE TABLE assignment_requests (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id   UUID NOT NULL REFERENCES users(id),
    target_user_id UUID NOT NULL REFERENCES users(id),
    approver_id    UUID REFERENCES users(id),       -- מי אישר (ריק עד אישור)
    -- פרטי המשימה המוצעת:
    title          TEXT NOT NULL,
    description    TEXT,
    priority       task_priority NOT NULL DEFAULT 'medium',
    due_date       DATE,
    -- מצב:
    status         request_status NOT NULL DEFAULT 'pending',
    created_task_id UUID REFERENCES tasks(id),       -- המשימה שנוצרה (לאחר אישור)
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at    TIMESTAMPTZ
);
CREATE INDEX idx_assignreq_target ON assignment_requests(target_user_id);
CREATE INDEX idx_assignreq_status ON assignment_requests(status);

-- ---------- task transfers (העברת משימות נבחרות) ----------
CREATE TABLE task_transfer_requests (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    from_user_id UUID NOT NULL REFERENCES users(id),
    to_user_id   UUID NOT NULL REFERENCES users(id),
    status       transfer_status NOT NULL DEFAULT 'pending',
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at  TIMESTAMPTZ,
    CONSTRAINT chk_transfer_diff_users CHECK (from_user_id <> to_user_id)
);

CREATE TABLE task_transfer_items (
    transfer_id UUID NOT NULL REFERENCES task_transfer_requests(id) ON DELETE CASCADE,
    task_id     UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    PRIMARY KEY (transfer_id, task_id)
);

-- ---------- audit_log (append-only) ----------
CREATE TABLE audit_log (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_id    UUID REFERENCES users(id),
    action      TEXT NOT NULL,        -- e.g. 'task.created', 'status.changed'
    entity_type TEXT NOT NULL,        -- e.g. 'task', 'user', 'assignment_request'
    entity_id   UUID,
    details     JSONB,                -- מטען גמיש (before/after וכו')
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_audit_entity ON audit_log(entity_type, entity_id);
CREATE INDEX idx_audit_actor  ON audit_log(actor_id);
CREATE INDEX idx_audit_time   ON audit_log(created_at);

-- =====================================================================
--  שאילתת ההיררכיה (לשימוש ב-HierarchyService)
--  דוגמה: כל הכפופים בכל הרמות (תת-העץ) של משתמש נתון.
-- =====================================================================
-- WITH RECURSIVE subtree AS (
--     SELECT subordinate_id FROM management_edges WHERE manager_id = $1
--     UNION
--     SELECT e.subordinate_id
--     FROM management_edges e
--     JOIN subtree s ON e.manager_id = s.subordinate_id
-- )
-- SELECT subordinate_id FROM subtree;
