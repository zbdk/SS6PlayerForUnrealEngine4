---
name: include-error-fix
description: >
  build.bat/build.shのビルドログからC++のインクルード不足エラーを検出し、
  #include追加と前方宣言の追加のみでビルドエラーを修正するスキル。
  「ビルドエラー修正」「インクルードエラー」「前方宣言」「C++コンパイルエラー」
  「undeclared identifier」「undefined class」「incomplete type」といったキーワードに反応する。
---

# include-error-fix

C++ビルドログからインクルード不足・前方宣言不足によるエラーを検出し、最小限の修正（`#include` 追加と前方宣言の追加のみ）でビルドを通すスキル。

## 前提条件

- ワークスペースルートに `files/build.bat`（Windows）または `files/build.sh`（Mac）が存在する
- ビルド結果はビルドスクリプトを実行することで得られる
- 対象はUnreal Engine C++プロジェクト

## プラットフォーム判定

実行環境のOSに応じてビルドスクリプトとエラーパターンを切り替える:

- **Windows**: `files/build.bat` を使用、MSVCエラー形式（`error C####`）
- **Mac**: `files/build.sh` を使用、Clangエラー形式（`error:` メッセージ）

## 手順

### 1. ビルドの実行

**Windows:**
```powershell
cmd /c "files\build.bat"
```

**Mac:**
```bash
bash files/build.sh
```

- ビルドが成功した場合（Exit Code: 0）は作業完了
- ビルド結果は `files/out.log` に出力される。ビルド失敗時はこのファイルを解析対象とする

### 2. エラーログの解析

ビルドログは非常に長くなるため、全体を読み込まない。以下の手順で効率的にエラーを抽出する:

#### a. エラー行の抽出

`files/out.log` からgrepでエラー行のみを抜き出す:

**Windows (MSVC):**
```
grep_search で ": error C" または ": fatal error" パターンで files/out.log を検索
```

または PowerShell で:
```powershell
Select-String -Path "files\out.log" -Pattern ": error C|: fatal error" | Select-Object -First 30
```

**Mac (Clang):**
```
grep_search で ": error:" または ": fatal error:" パターンで files/out.log を検索
```

またはシェルで:
```bash
grep -n ": error:\|: fatal error:" files/out.log | head -30
```

#### b. エラーの文脈確認

各エラーの原因を正確に把握するために、`files/out.log` のエラー行の前後10行程度を確認する:

**Windows:**
```powershell
# エラー行番号が分かった場合、前後10行を抽出
Get-Content "files\out.log" | Select-Object -Skip ($lineNum - 10) -First 20
```

**Mac:**
```bash
sed -n "$((lineNum-10)),$((lineNum+10))p" files/out.log
```

または `read_file` で `files/out.log` の該当行付近を `offset` と `limit` を指定して読む。

#### c. 対象エラーパターン

**Windows (MSVC):**

- `error C2079` — 未定義のクラスの使用
- `error C2061` — 未定義の識別子（型名）
- `error C2065` — 定義されていない識別子
- `error C2143` — 構文エラー（インクルード不足に起因）
- `error C2504` — 基底クラスが定義されていない
- `error C2511` — メンバー関数が宣言されていない
- `error C2825` — スコープ解決演算子の左側が不正
- `error C2510` — クラス名でない
- `error C3861` — 識別子が見つからない
- `error C4430` — 型指定子がない
- `error C2955` — テンプレート引数リストが必要
- `error C2923` — 有効なテンプレート型引数でない
- `error C1083` — ファイルを開けない（インクルードファイル）
- `fatal error C1189` — #error ディレクティブ

**Mac (Clang):**

- `unknown type name` — 未定義の型名
- `use of undeclared identifier` — 未宣言の識別子
- `no member named` — メンバーが見つからない
- `incomplete type` — 不完全型の使用
- `no type named` — 名前空間/クラス内に型がない
- `must use 'class' tag to refer to type` — 前方宣言なしのクラス参照
- `variable has incomplete type` — 不完全型の変数宣言
- `base class has incomplete type` — 基底クラスが不完全型
- `'XXXX' file not found` — インクルードファイルが見つからない
- `no matching function for call to` — 関数が見つからない（ヘッダー不足の場合）
- `cannot initialize` — 型の初期化失敗（定義不足の場合）

### 3. エラーの分類と根本原因の特定

エラーメッセージからインクルード不足の根本原因を特定する。連鎖エラー（1つのインクルード不足から派生する多数のエラー）を識別し、根本原因のみを修正対象とする。

**根本原因特定のヒント:**
- `SPRITESTUDIO6_API` のようなDLLEXPORTマクロが未定義 → モジュールのAPIヘッダーまたはMinimalインクルードが不足
- 基底クラスが未定義 → 基底クラスのヘッダーが不足
- 型が未定義だがポインタ/参照のみで使用 → 前方宣言で対応可能
- 型が未定義で実体として使用（継承、メンバ変数、sizeof等）→ ヘッダーのインクルードが必要

### 4. 修正の実施

**修正は以下の2種類のみ**に限定する。ロジックの変更やコードの書き換えは行わない:

#### a. #include の追加

```cpp
// 例: 特定のクラスが未定義の場合、そのクラスが定義されているヘッダーを直接指定
#include "Widgets/SPanel.h"
```

**最小インクルードの原則:**
- 必要最小限のヘッダーのみを追加する。大きな集約ヘッダーよりも、個別の定義ヘッダーを優先する
- `CoreMinimal.h` や `Engine.h` のような大きなヘッダーは追加しない。代わりに必要な型が定義されている具体的なヘッダーを特定して追加する
- **PCH（プリコンパイルドヘッダー）のインクルードは絶対に追加しない**（例: `SpriteStudio6PrivatePCH.h` 等）
- 既存の `#include` ブロックの適切な位置に追加する
- UE のインクルード規則に従う（モジュール名/パスを正しく指定）

**ヘッダー選定の優先順位:**
1. 前方宣言で解決できるなら前方宣言を使う（#include より軽量）
2. 型が定義されている最小のヘッダーを特定して追加する
3. 不明な場合はプロジェクト内を検索して正確な定義元ヘッダーを見つける

#### b. 前方宣言の追加

```cpp
// 例: ポインタ/参照でのみ使用される場合
class FSsRenderOffScreen;
struct FSsPlayerWidget;
```

- ヘッダーファイルの `#include` ブロックの直後、クラス定義の前に配置する
- 前方宣言で解決できるのはポインタ・参照・TSharedPtr等の不完全型で使用可能な場合のみ
- **前方宣言を優先**: #include を追加する前に、前方宣言で解決可能か必ず検討する

### 5. 修正後の検証

修正後、再度ビルドを実行して `files/out.log` を確認する:

**Windows:**
```powershell
cmd /c "files\build.bat"
```

**Mac:**
```bash
bash files/build.sh
```

- ビルドが通ったら完了
- まだエラーが残っている場合は手順2に戻る
- **最大5回のイテレーション**で解決を試みる。5回で解決しない場合は、残っているエラーを報告してユーザーに判断を委ねる

## 制約事項

- **インクルード追加と前方宣言の追加のみ**を行う。それ以外のコード変更は一切行わない
- **最小限のインクルード**を心がける。集約ヘッダーや大きなヘッダーは使わない
- **PCHのインクルードは禁止**。`*PrivatePCH.h` や `*PCH.h` のようなファイルは追加しない
- `CoreMinimal.h` や `Engine.h` の追加は禁止。具体的な型定義ヘッダーを使う
- ロジック変更、関数の追加・削除・変更は禁止
- クラスの定義変更、メンバの追加・削除は禁止
- Build.csやTarget.csの変更は禁止
- 修正対象外のエラー（リンクエラー、ロジックエラー等）が検出された場合はユーザーに報告する
- **Mac固有の注意**: Clangの `-Werror` によって警告がエラーに昇格される場合がある（例: `-Wunreachable-code`, `-Wunreachable-code-return`, `-Wunreachable-code-break`）。これらはインクルード不足ではないため修正対象外とし、ユーザーに報告する

## UEプロジェクト固有の知識

### よくあるインクルード不足パターン

| エラーの症状 | 原因 | 対処 |
|---|---|---|
| `XXX_API` マクロが未定義 | モジュールの公開ヘッダー未インクルード | プロジェクト内でマクロ定義を検索し、定義元の最小ヘッダーを追加 |
| `SPanel`, `SWidget` 等が未定義 | Slate系ヘッダー不足 | `#include "Widgets/SPanel.h"` 等、個別ヘッダーを追加 |
| `UObject`, `AActor` 等が未定義 | Engine系ヘッダー不足 | `#include "GameFramework/Actor.h"` 等、個別ヘッダーを追加 |
| `FVector`, `FRotator` 等が未定義 | Math系ヘッダー不足 | `#include "Math/Vector.h"` 等を追加 |
| ポインタ/参照のみで型が使われている | 前方宣言不足 | `class FClassName;` を追加（#includeより軽量） |

### モジュールAPIマクロの解決

`MODULENAME_API` マクロのエラーは、そのモジュールの定義ヘッダーが含まれていないことを意味する。プロジェクト内でマクロの定義元を `grep` して特定し、その最小ヘッダーを追加する。`CoreMinimal.h` で解決しようとしてはならない。

### インクルードパスの確認方法

対象プロジェクトの `Build.cs` ファイルの `PublicIncludePaths` / `PrivateIncludePaths` を確認し、正しいパスでインクルードする。
