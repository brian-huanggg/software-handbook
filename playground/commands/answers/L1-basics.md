# L1 生存（Q1–Q30） 解答

## Q1

```bash
mkdir -p ~/out
ls -A ~/shop > ~/out/Q01.txt
```

`~/out/Q01.txt` 的內容（lab 容器的 locale 是 `C.UTF-8`）：

```
.env
.github
.gitignore
Makefile
README.md
config
logs
src
```

**思路**：Unix 沒有「隱藏」屬性，只是 `ls` 預設略過名稱以 `.` 開頭的項目。`-a`（all）列出全部，`-A`（almost all）列出全部但略過 `.` 與 `..`。`ls` 在 stdout 不是終端機時，會改成每行一個名稱，所以不需要 `-1`。直接給 `ls` 路徑參數，就不用先 `cd`，也不會改變目前的工作目錄。

**延伸思考解答**：

1. 行數從 8 變 10，`wc -l` 與 `grep -cx '\.\.\?'` 失敗，`head -n 1` 也變成 `.`。`.` 是目錄自己，`..` 是上層目錄，每個目錄都有這兩個項目。用 `ls -ai ~/shop` 比對 inode 號碼，可以看到 `.` 與 `~/shop` 相同，`..` 與 `~` 相同。
2. `ls` 會檢查 stdout 是不是終端機（`isatty`）。是終端機就排成多欄並可能上色，不是就每行一個、不上色。`ls -A ~/shop | cat` 也會得到每行一個。很多指令都這樣做，例如 `grep --color=auto`。
3. `C.UTF-8` 依字元編碼排序：`.`（0x2E）最前，大寫（0x41–0x5A）在小寫（0x61–0x7A）之前。`en_US.UTF-8` 依語言規則排序，會忽略標點並不分大小寫，所以 `.env` 會排在 `config` 與 `logs` 之間。驗證腳本比對的是整份檔案，順序不同就會判錯，所以 lab 固定使用 `C.UTF-8`。之後的 `sort`（L1 Q25、L2 Q41）也受同樣的影響。
4. 兩種做法：
   - 給路徑參數：`ls -A ~/shop > ~/out/Q01.txt`，在任何目錄都能執行。
   - 用子 shell 暫時切換：`(cd ~/shop && ls -A) > ~/out/Q01.txt`，括號結束後回到原本的目錄。

   不建議 `cd ~/shop; ls -A > ~/out/Q01.txt`：`cd` 失敗時 `;` 仍會執行 `ls`，結果變成目前目錄的清單。用 `&&` 才會在 `cd` 失敗時停止（L1 Q29 會深入 exit code）。

**常見錯誤**：

- 用 `ls -a`：多出 `.` 與 `..`，見延伸思考 1。
- 用 `ls -la` 或 `ls -lA`：多出權限、擁有者、大小、日期，第一行還多一行 `total`。
- 用 `ls -R` 或 `find ~/shop`：展開了子目錄。`find` 還會加上 `~/shop/` 前綴，並把 `~/shop` 本身列在第一行。
- 用 `ls ~/shop/.*`：只列出隱藏項目，漏掉其他 5 個。`ls` 還會展開匹配到的目錄（`.github`），並印出完整路徑。舊版 Bash（5.2 之前）的 `.*` 還會匹配到 `.` 與 `..`。glob 在 L1 Q19 會深入。
- 寫成 `ls -A ~/shop > ~/out/Q01.txt` 但沒有 `~/out` 目錄：Bash 會報 `No such file or directory`，因為 `>` 不會自動建立目錄。先 `mkdir -p ~/out`。
