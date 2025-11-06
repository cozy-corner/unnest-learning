# PostgreSQL UNNEST 学習プロジェクト

PostgreSQL の `UNNEST` 関数を実践的に学ぶためのプロジェクトです。

## UNNEST とは？

`UNNEST` は PostgreSQL の配列を行に展開する関数です。配列型のデータを扱う際に非常に便利で、以下のようなケースで使用されます：

- 配列データを個別の行として扱いたい
- 配列同士を結合したい
- 配列要素に対してフィルタリングや集計を行いたい

## 環境構築

### 前提条件

- Docker Desktop がインストールされていること
- Docker Compose が使用可能であること

### セットアップ手順

1. PostgreSQL コンテナを起動：

```bash
docker-compose up -d
```

2. コンテナが正常に起動したことを確認：

```bash
docker-compose ps
```

3. PostgreSQL に接続：

```bash
docker exec -it unnest-learning-postgres psql -U postgres -d unnest_learning
```

## 学習の進め方

### 1. 初期データの確認

コンテナ起動時に `init.sql` が自動実行され、サンプルデータが作成されます。

### 2. 基本的な使い方を学ぶ

```bash
docker exec -i unnest-learning-postgres psql -U postgres -d unnest_learning -e < examples/01_basic_unnest.sql
```

### 3. 応用例を試す

```bash
docker exec -i unnest-learning-postgres psql -U postgres -d unnest_learning -e < examples/02_advanced_unnest.sql
```

### 4. インタラクティブに試す

```bash
docker exec -it unnest-learning-postgres psql -U postgres -d unnest_learning
```

接続後、自由に SQL を実行して試すことができます。

## 学べる内容

### 1. UNNEST の基本的な挙動

配列を行に展開する基本的な使い方：

```sql
-- 配列を個別の行に展開
SELECT unnest(ARRAY['A', 'B', 'C']) AS item;
-- 結果: 3行が返される（A, B, C）

-- テーブルの配列カラムを展開
SELECT name, unnest(skills) AS skill
FROM employees;
-- 各社員のスキルが個別の行として展開される
```

### 2. LATERAL との組み合わせ

`LATERAL` を使うことで、左側のテーブルの列を参照しながら UNNEST できます：

```sql
-- CROSS JOIN LATERAL で各行の配列を参照
SELECT e.name, skill
FROM employees e
CROSS JOIN LATERAL unnest(e.skills) AS skill;

-- 暗黙的な LATERAL（上記と同じ結果）
SELECT name, unnest(skills) AS skill
FROM employees;
```

### 3. WITH ORDINALITY - 順序番号の取得

配列要素に順序番号（1始まり）を付けることができます：

```sql
SELECT name, skill, position
FROM employees
CROSS JOIN LATERAL unnest(skills) WITH ORDINALITY AS t(skill, position);
-- 各スキルが配列の何番目かを取得
```

**重要な点：**
- 順序番号は 1 から始まる（0 ではない）
- エイリアスで両方のカラム名を指定する必要がある

### 4. INSERT での正規化 - 実務での重要パターン

配列として保存されているデータを正規化されたテーブルに展開：

```sql
-- 配列カラムを持つテーブル
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name TEXT,
    email_addresses TEXT[]  -- 複数メールが配列
);

-- 正規化されたテーブル
CREATE TABLE user_emails (
    user_id INTEGER,
    email TEXT,
    email_order INTEGER
);

-- 配列を展開して一括INSERT
INSERT INTO user_emails (user_id, email, email_order)
SELECT u.id, email, email_order
FROM users u
CROSS JOIN LATERAL unnest(u.email_addresses) WITH ORDINALITY AS t(email, email_order);
```

**このパターンが必要な場面：**
- レガシーシステムからの移行
- 配列型から正規化されたリレーショナル設計への変換
- 配列データを VALUES 句では展開できない

### 5. 複数配列の同時展開（ZIP動作）

複数の配列を並行して展開：

```sql
SELECT * FROM unnest(
    ARRAY['Python', 'Java', 'Go'],
    ARRAY[5, 4, 3]
) AS t(language, level);
-- (Python, 5), (Java, 4), (Go, 3) の3行が返される
```

長さが異なる場合、短い方は NULL で埋められます。

## プロジェクト構成

```
.
├── docker-compose.yml       # Docker Compose 設定
├── init.sql                 # 初期データ作成スクリプト
├── README.md                # このファイル
└── examples/
    ├── 01_basic_unnest.sql      # 基本的な使用例
    └── 02_advanced_unnest.sql   # 応用的な使用例
```

## よく使うコマンド

### コンテナ起動

```bash
docker-compose up -d
```

### コンテナ停止

```bash
docker-compose down
```

### データを完全に削除して再起動

```bash
docker-compose down -v
docker-compose up -d
```

### PostgreSQL に接続

```bash
docker exec -it unnest-learning-postgres psql -U postgres -d unnest_learning
```

### SQL ファイルを実行

```bash
docker exec -i unnest-learning-postgres psql -U postgres -d unnest_learning -e < path/to/file.sql
```

## トラブルシューティング

### ポート 5432 が既に使用されている

既に PostgreSQL が起動している場合、docker-compose.yml のポート設定を変更してください：

```yaml
ports:
  - "5433:5432"  # ホスト側のポートを変更
```

### コンテナが起動しない

ログを確認：

```bash
docker-compose logs postgres
```

## 参考リンク

- [PostgreSQL 公式ドキュメント - UNNEST](https://www.postgresql.org/docs/17/functions-array.html)
- [PostgreSQL 配列型](https://www.postgresql.org/docs/17/arrays.html)
