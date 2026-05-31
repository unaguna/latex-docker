# docker container による LaTeX 環境

## 前提条件

- `docker` と vscode を使用できること

## 使用手順

1. このリポジトリをクローンもしくはダウンロードし、vscode で開く。

2. vscode の「Reopen in Container...」で、先ほど起動したコンテナ上の vscode を開く。(初回は vscode-server をコンテナにインストールするため時間がかかる)

### テンプレートを基にしたPDF生成手順

1. `src` ディレクトリ内に、テンプレートとなる tex ファイルを作成する。テンプレート内の値を埋め込む箇所には `{{変数名}}` と記載する。例は次のとおり。

    ```latex
    \documentclass[dvipdfmx,b5paper,12pt]{article}
    \begin{document}
    Name: {{firstname}} {{lastname}}

    Age: {{age}}
    \end{document}
    ```

2. `src` ディレクトリ内に、埋め込む値をスペース区切りで記入したファイルを用意する。1行目はヘッダーとして変数名をスペース区切りで記入し、2行目以降は埋め込む値を記入する。例は次のとおり。

    ```
    firstname lastname age
    John Smith 22
    Mike Johnson 30
    ```

3. `renderpdf.sh --values=<2のファイルパス> <1のファイルパス>` を実行すると、`dist/pdf/` 内にPDFファイルが生成される。
