-- ========================================
-- PostgreSQL UNNEST 基本的な使用例
-- ========================================

-- 1. 最もシンプルな UNNEST の使用
-- 配列を個別の行として取り出す
SELECT unnest(ARRAY['Apple', 'Banana', 'Cherry']) AS fruit;

-- 数値配列の展開
SELECT unnest(ARRAY[1, 2, 3, 4, 5]) AS number;

-- 2. テーブルの配列カラムを展開
-- 社員のスキル配列を個別の行として展開
SELECT
    name,
    unnest(skills) AS skill
FROM employees
ORDER BY name;

-- 3. WITH ORDINALITY - インデックス付き展開
-- 各スキルが何番目に記載されているかを表示
SELECT
    name,
    skill,
    skill_order
FROM employees
CROSS JOIN LATERAL unnest(skills) WITH ORDINALITY AS t(skill, skill_order)
WHERE name = '田中太郎';

-- 4. 配列の長さと UNNEST
SELECT
    name,
    array_length(skills, 1) AS skill_count,
    skills AS all_skills,
    unnest(skills) AS individual_skill
FROM employees
WHERE name IN ('田中太郎', '鈴木一郎')
ORDER BY name, individual_skill;

-- 5. UNNEST と JOIN
-- プロジェクトメンバーの詳細表示
SELECT
    p.name AS project_name,
    e.name AS member_name,
    e.department
FROM projects p
CROSS JOIN unnest(p.member_ids) AS member_id
JOIN employees e ON e.id = member_id
WHERE p.name = '新ECサイト構築'
ORDER BY e.name;

-- 6. UNNEST での NULL 処理
-- NULL を含む配列の UNNEST
SELECT unnest(ARRAY[1, 2, NULL, 4, 5]) AS number;

-- NULL を除外する場合
SELECT number
FROM unnest(ARRAY[1, 2, NULL, 4, 5]) AS number
WHERE number IS NOT NULL;

-- 7. 配列のフィルタリング
-- 特定条件に合う配列要素のみ展開
SELECT
    name,
    skill
FROM employees
CROSS JOIN unnest(skills) AS skill
WHERE skill IN ('Python', 'SQL')
ORDER BY name, skill;
