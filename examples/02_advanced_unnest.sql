-- ========================================
-- PostgreSQL UNNEST 応用例
-- ========================================

-- 1. 複数の配列を同時に展開（ZIP動作）
-- 2つの配列を並行して展開
SELECT
    unnest(ARRAY['Monday', 'Tuesday', 'Wednesday']) AS day,
    unnest(ARRAY[1, 2, 3]) AS day_number;

-- 長さが異なる配列（短い方はNULLで埋められる）
SELECT
    unnest(ARRAY['A', 'B', 'C', 'D']) AS letter,
    unnest(ARRAY[1, 2]) AS number;

-- 2. UNNEST と CASE文
-- スキルをカテゴリ分け
SELECT
    name,
    skill,
    CASE
        WHEN skill IN ('Python', 'JavaScript', 'Java', 'Go', 'TypeScript') THEN 'プログラミング言語'
        WHEN skill IN ('SQL', 'PostgreSQL') THEN 'データベース'
        WHEN skill IN ('Docker', 'Kubernetes', 'AWS', 'GCP', 'Terraform') THEN 'インフラ'
        ELSE 'その他'
    END AS category
FROM employees
CROSS JOIN unnest(skills) AS skill
ORDER BY name, category;

-- 3. サブクエリでの UNNEST
-- 特定のスキルを持つ社員の他のスキルを表示
SELECT DISTINCT
    e1.name,
    other_skill
FROM employees e1
CROSS JOIN unnest(e1.skills) AS other_skill
WHERE EXISTS (
    SELECT 1
    FROM unnest(e1.skills) AS s
    WHERE s = 'Python'
)
AND other_skill != 'Python'
ORDER BY e1.name, other_skill;

-- 4. 配列要素のペア生成（CROSS JOIN UNNEST）
-- プロジェクトのタグの組み合わせを生成
SELECT DISTINCT
    p.name,
    t1.tag AS tag1,
    t2.tag AS tag2
FROM projects p
CROSS JOIN unnest(p.tags) AS t1(tag)
CROSS JOIN unnest(p.tags) AS t2(tag)
WHERE t1.tag < t2.tag
ORDER BY p.name, t1.tag, t2.tag;

-- 5. UNNEST と LEFT JOIN
-- 全社員とそのスキル（スキルがない社員も表示）
SELECT
    e.name,
    COALESCE(skill, 'スキルなし') AS skill
FROM employees e
LEFT JOIN LATERAL unnest(e.skills) AS skill ON true
ORDER BY e.name;

-- 6. 配列要素のインデックスを使った条件分岐
-- 最初のスキルと2番目以降を区別
SELECT
    name,
    skill,
    CASE
        WHEN idx = 1 THEN '主要スキル'
        ELSE '補助スキル'
    END AS skill_type
FROM employees
CROSS JOIN LATERAL unnest(skills) WITH ORDINALITY AS t(skill, idx)
ORDER BY name, idx;

-- 7. 複数テーブルの配列を結合
-- プロジェクトメンバーとタグを同時に展開
SELECT
    p.name AS project_name,
    e.name AS member_name,
    tag
FROM projects p
CROSS JOIN unnest(p.member_ids) AS member_id
CROSS JOIN unnest(p.tags) AS tag
JOIN employees e ON e.id = member_id
WHERE p.name = '新ECサイト構築'
ORDER BY e.name, tag;

-- 8. Bulk Insert with UNNEST
-- 配列から複数行を一括挿入
CREATE TEMP TABLE temp_skills (
    skill_name TEXT,
    skill_level INTEGER
);

INSERT INTO temp_skills (skill_name, skill_level)
SELECT * FROM unnest(
    ARRAY['Python', 'Java', 'Go', 'Rust'],
    ARRAY[5, 4, 3, 2]
);

SELECT * FROM temp_skills;

DROP TABLE temp_skills;

-- 9. UPDATE with UNNEST
-- 配列を使った複数行の一括更新
CREATE TEMP TABLE temp_employees AS
SELECT id, name, department FROM employees;

UPDATE temp_employees
SET department = u.new_dept
FROM unnest(
    ARRAY[1, 2, 3],
    ARRAY['新開発部', '新開発部', '新データ分析部']
) AS u(emp_id, new_dept)
WHERE temp_employees.id = u.emp_id;

SELECT id, name, department FROM temp_employees WHERE id IN (1, 2, 3);

DROP TABLE temp_employees;

-- 10. 配列データを正規化テーブルに展開してINSERT
-- ユーザーのメールアドレス配列を別テーブルに展開
CREATE TEMP TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email_addresses TEXT[]
);

INSERT INTO users (name, email_addresses) VALUES
    ('山田太郎', ARRAY['yamada@example.com', 'yamada.taro@company.com']),
    ('佐藤花子', ARRAY['sato@example.com', 'hanako.sato@company.com', 'h.sato@personal.com']),
    ('鈴木一郎', ARRAY['suzuki@example.com']);

-- 正規化されたメールアドレステーブル
CREATE TEMP TABLE user_emails (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    email TEXT,
    email_order INTEGER
);

-- 配列からレコードに展開してINSERT
INSERT INTO user_emails (user_id, email, email_order)
SELECT
    u.id,
    email,
    email_order
FROM users u
CROSS JOIN LATERAL unnest(u.email_addresses) WITH ORDINALITY AS t(email, email_order);

-- 結果確認
SELECT
    u.name,
    ue.email,
    ue.email_order
FROM users u
JOIN user_emails ue ON u.id = ue.user_id
ORDER BY u.id, ue.email_order;

DROP TABLE user_emails;
DROP TABLE users;
