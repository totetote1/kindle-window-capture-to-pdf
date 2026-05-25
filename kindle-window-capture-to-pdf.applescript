use framework "Foundation"
use framework "AppKit"
use framework "PDFKit"
use scripting additions

(*
Kindle Window Capture to PDF

注意:
- このスクリプトは、macOS上のKindleアプリのウィンドウを連続スクリーンショットし、
  PNG画像をPDFKitで1つのPDFにまとめるAppleScriptです。
- 著作権・利用規約を守り、自分に権利のあるコンテンツ、または私的利用の範囲でのみ使用してください。
- 生成したPDFの配布・共有・販売は禁止されている場合があります。
*)

-- 1. セットアップ
set startPage to (display dialog "開始ページ番号（連番用）:" default answer "1")'s text returned as integer
set maxPages to ((display dialog "最大撮影枚数:" default answer "500")'s text returned) as integer
set waitTime to ((display dialog "ページめくり後の待機秒数:" default answer "1.5")'s text returned) as number
set btnDir to button returned of (display dialog "めくり方向を選択してください" buttons {"左（縦書き）", "右（横書き）"} default button "左（縦書き）")

-- 保存先フォルダの作成（ダウンロードフォルダ内）
set downloadPath to POSIX path of (path to downloads folder)
set tempFolderName to "kindle_temp_" & (do shell script "date +%Y%m%d_%H%M%S")
set tempFolderPath to downloadPath & tempFolderName & "/"
do shell script "mkdir -p " & quoted form of tempFolderPath

-- 2. Kindleウィンドウの取得
tell application "System Events"
	set targetApp to "Kindle"
	if exists process targetApp then
		tell process targetApp
			set frontmost to true
			delay 1.5
			set winPos to position of window 1
			set winSize to size of window 1
		end tell
	else
		display dialog "Kindleアプリが見つかりません。起動してから再実行してください。"
		return
	end if
end tell

set posX to item 1 of winPos
set posY to item 2 of winPos
set sizeW to item 1 of winSize
set sizeH to item 2 of winSize
set rect to (posX as integer as string) & "," & (posY as integer as string) & "," & (sizeW as integer as string) & "," & (sizeH as integer as string)

-- 3. キャプチャループ
set capturedFiles to {}
set lastMD5 to "" -- 前のページのハッシュ
set sameCount to 0 -- 重複判定用

display notification "撮影を開始します..." with title "Kindle自動化"

repeat with i from 0 to (maxPages - 1)
	set fileIndex to (startPage + i) as string
	repeat while length of fileIndex < 4
		set fileIndex to "0" & fileIndex
	end repeat

	set fileName to "page_" & fileIndex & ".png"
	set filePath to tempFolderPath & fileName

	-- 描画待ち
	delay 0.2

	-- キャプチャ実行
	do shell script "screencapture -x -R" & quoted form of rect & " " & quoted form of filePath

	-- 重複チェック（最終ページ検知）
	set currentMD5 to do shell script "md5 -q " & quoted form of filePath
	if currentMD5 is lastMD5 then
		set sameCount to sameCount + 1
		if sameCount >= 2 then -- 2回連続で同じなら終了
			do shell script "rm " & quoted form of filePath -- 重複分を削除
			display notification "最終ページを検知しました。変換に移行します。" with title "Kindle自動化"
			exit repeat
		end if
	else
		set sameCount to 0
		set lastMD5 to currentMD5
		copy fileName to end of capturedFiles

		-- ページめくり（新しい画像が撮れた時だけめくる）
		tell application "System Events"
			if btnDir is "左（縦書き）" then
				key code 123 -- left arrow
			else
				key code 124 -- right arrow
			end if
		end tell
		delay waitTime
	end if
end repeat

-- 4. PDFへの変換
set pdfOutputName to "Kindle_Book_" & (do shell script "date +%Y%m%d_%H%M%S") & ".pdf"
set finalPdfPath to downloadPath & pdfOutputName

display notification "PDFを生成中..." with title "Kindle自動化"

try
	my createPDFFromImages(tempFolderPath, finalPdfPath, capturedFiles)

	-- 5. 完了通知
	set dialogResult to display dialog "PDFが完成しました！" & return & "保存先: " & finalPdfPath buttons {"一時ファイルを削除", "フォルダを開く"} default button "フォルダを開く"

	if button returned of dialogResult is "一時ファイルを削除" then
		do shell script "rm -rf " & quoted form of tempFolderPath
	else
		do shell script "open " & quoted form of downloadPath
	end if

on error errMsg
	display dialog "PDF作成中にエラーが発生しました：" & return & errMsg
end try

---------------------------------------------------------
-- サブルーチン：PDF作成 (PDFKit)
---------------------------------------------------------
on createPDFFromImages(sourceDir, outPath, fileList)
	if (count of fileList) is 0 then
		error "PDF化する画像がありません。"
	end if

	set outURL to current application's |NSURL|'s fileURLWithPath:outPath
	set thePDFDoc to current application's PDFDocument's alloc()'s init()

	set idx to 0
	repeat with fName in fileList
		set fPath to sourceDir & fName
		set theImage to (current application's NSImage's alloc()'s initWithContentsOfFile:fPath)
		if theImage is not missing value then
			set thePDFPage to (current application's PDFPage's alloc()'s initWithImage:theImage)
			(thePDFDoc's insertPage:thePDFPage atIndex:idx)
			set idx to idx + 1
		end if
	end repeat

	if idx is 0 then
		error "有効な画像を読み込めませんでした。"
	end if

	if not (thePDFDoc's writeToURL:outURL) then
		error "PDFの書き出しに失敗しました。"
	end if
end createPDFFromImages
