<div align="center">

<img src="assets/icon-1024.png" width="132" alt="PDF Toolbox">

# PDF Toolbox

**[中文](README.md) | English**

**PDF Merge · Watermark · Remove Watermark · Page Manager**

Tile multiple invoice PDFs / images onto a single page in a rows × columns layout, add watermarks,
remove text watermarks, organize pages — and, when needed, strip the text layer for a secure export.<br>
A native macOS desktop app with a Ribbon interface. Everything is processed locally: no network, no uploads.

![macOS 11+](https://img.shields.io/badge/macOS-11%2B-000000?logo=apple&logoColor=white)
![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-arm64-2f6f4e)
![Python](https://img.shields.io/badge/Python-3.9%2B-3776ab?logo=python&logoColor=white)
![Version](https://img.shields.io/badge/version-3.1.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

![Main window: layer list + file preview](assets/界面-图层列表与文件预览.png)

## Contents

- [What is this](#what-is-this)
- [Download & install](#download--install)
- [Getting started in 3 steps](#getting-started-in-3-steps)
- [Features in detail](#features-in-detail)
  - [1. PDF Merge (N-up layout)](#1-pdf-merge-n-up-layout)
  - [2. PDF Watermark](#2-pdf-watermark)
  - [3. Remove Watermark](#3-remove-watermark)
  - [4. Page Manager](#4-page-manager)
  - [5. Secure Export](#5-secure-export)
  - [6. Layer-based file management](#6-layer-based-file-management)
  - [7. Printing](#7-printing)
- [Interface previews](#interface-previews)
- [Run from source](#run-from-source)
- [Build from source](#build-from-source)
- [Project structure](#project-structure)
- [Tests](#tests)
- [Technical notes](#technical-notes)
- [FAQ](#faq)
- [Version info](#version-info)
- [License](#license)

---

## What is this

A small macOS desktop tool that started out solving one problem: **tiling a pile of invoice PDFs
onto a single sheet of paper for expense claims**.

The manual way — open every PDF, screenshot it, drag the shots into Word and lay them out — takes
half an hour for ten invoices and easily scrambles the order. This tool reduces the whole job to
"drag in → pick a layout → click merge", and hands back a finished PDF.

It has since grown into a local PDF toolbox. On top of N-up layout it does five adjacent jobs:
**watermarking**, **watermark removal**, **page management**, **secure export** (turning a PDF into
an image-only, non-copyable version) and **printing**. All of them share one "layer"-style file
list, and every result lands back in that list so you can chain operations.

The interface is bilingual (简体中文 / English): it follows your system language by default and can
be switched any time from the **Language** menu in the top bar (the change applies after a restart).

**Good for**: invoices, expense receipts, vouchers, scanned contracts, photos of paper documents.
**Not for**: archives that must keep a searchable text layer (use an OCR-based workflow instead).

## Download & install

Download from the [Releases](https://github.com/liyu253178/pdf-merger-macos/releases/tag/v3.1.0) page:

| | |
|---|---|
| **Download** | [`PDF-Toolbox-v3.1.0-macOS-arm64.zip`](https://github.com/liyu253178/pdf-merger-macos/releases/download/v3.1.0/PDF-Toolbox-v3.1.0-macOS-arm64.zip) (42.7 MB, release asset) |
| **Install** | Unzip, drag `PDF 工具箱.app` into your Applications folder |
| **Requires** | macOS 11 Big Sur or later, Apple Silicon (M-series) |
| **SHA-256** | `eed3402bfcf48415695787adff40448458976b002b5477df34230fed5781a141` |

> **Blocked on first launch?** The package is not signed with an Apple Developer ID, so macOS will
> say it cannot verify the developer. In Finder, **right-click the app → Open**, then click "Open"
> once more in the dialog; it will not ask again. If it is still blocked, go to
> "System Settings → Privacy & Security" and click "Open Anyway" at the bottom.
>
> You can also verify the download first:
> ```bash
> shasum -a 256 PDF-Toolbox-v3.1.0-macOS-arm64.zip
> ```

## Getting started in 3 steps

1. **Add files** — click "Add PDF" in the ribbon and select PDFs / JPGs / PNGs. Files appear in
   order in the layer list on the left.
2. **Pick a layout** — choose a paper size (A4 / A3 / Letter) and the rows × columns per sheet
   (default **3 rows × 2 columns**, 6 documents per page).
3. **Merge & export** — click "Merge & Export" on the far right and choose where to save.
   The result appears as a new layer at the top of the list.

The preview pane on the right always shows what you will get: **Effect Preview** renders the
current settings, while **File Preview** shows a PDF's pages exactly as they are.

## Features in detail

### 1. PDF Merge (N-up layout)

Tiles N documents onto one sheet, with adjustable rows and columns
(**default 3 × 2, six per page**). Core rules:

- **Every PDF is expanded page by page** — a 3-page PDF takes 3 cells; multi-page files never
  silently lose pages. This is a deliberate fix: several similar tools only take page 1 and
  never tell you.
- **Content is scaled proportionally** to fit its cell — never stretched.
- **Reading order** is left-to-right, top-to-bottom.
- Image files (JPG / PNG / TIF / BMP) are read and converted natively by PyMuPDF —
  **no Pillow dependency**.

### 2. PDF Watermark

- **Multiple lines of text**, each line independent; adjustable angle, **-45°** by default.
- Adjustable font size, color, opacity and tiling density.
- The default font is Microsoft YaHei; if it is not installed, the app falls back in order to
  PingFang → Hiragino Sans GB → STHeiti → the built-in CJK font, and the UI shows the
  **measured embedded size** of every candidate font (see Technical notes).
- The preview uses **your real file as the base**, so what you see is what you get.

### 3. Remove Watermark

- **Two entry points**: search by keyword, or auto-detect candidate objects.
- **Keyword search** only matches text and annotations — it will not mistake a 3D axonometric
  drawing, a photo or a logo on the same page for a watermark. This rule came from a real
  engineering-drawing sample: the watermark text and the drawing shared a page, and deleting
  "nearby images" would have damaged the content.
- **Auto-detect** lists text, annotation and standalone image objects. Watermarks already burned
  into the pixels of a scan are not OCR'd or repainted.
- **Precise down to a single text draw**: a header, two diagonal watermarks and a dimension note
  inside the same `BT…ET` block are handled separately — only the `Tj` / `TJ` draws that match
  the query are removed; body text and annotations stay.
- Detection results can be checked row by row; preview the "after removal" result before saving
  to a new file. The original file never changes.

### 4. Page Manager

- Single-document editing: pick a source PDF on the left, work in the **thumbnail grid** or the
  **single-page view** on the right.
- Delete pages; insert PDF pages, image pages or blank pages; image pages take a paper size and
  orientation.
- Drag to reorder, rotate, duplicate and delete, with **undo / redo**.
- Nothing is written until you export; switching documents, removing a document or closing the
  window with unexported changes asks for confirmation first.
- Editing always keeps at least one page, so you cannot export an empty PDF.

### 5. Secure Export

A fixed three-step pipeline: **apply watermark → split every page into an image → rebuild one
new PDF in the original order**.

The result contains only pixels, so recipients can **neither select and copy text, nor extract
form fields or annotations**.

- The original file is **never modified**; intermediates live in a temporary directory and are
  cleaned up on success and on failure alike.
- The result contains **no** text layer, annotation objects, form fields, hyperlinks or document
  metadata.
- Page count, order and page sizes match the original (a rotated page's `/Rotate` is baked into
  the pixels; the visible aspect ratio is identical, pixel for pixel).
- The trade-off, stated plainly: once text becomes pixels it is **no longer searchable**, and the
  file grows noticeably.

#### Four quality presets

"Sharp enough" depends on the content, not on one universal dpi number. The typical case is this
tool's home turf: 4 A4 invoices tiled 2×2 onto one A4 page leave body text at just **3.3 pt** —

| Render resolution | Pixel height of 3.3 pt text |
|---|---|
| 200 dpi | 9 px (strokes blur together) |
| 300 dpi | 14 px (crisp and readable) |
| 400 dpi | 18 px |

So the presets are semantic options instead of a dpi guessing game:

| Preset | Resolution | Format | Best for |
|---|---|---|---|
| Standard | 200 dpi | JPEG q92 | A quick look; smallest size |
| High | 300 dpi | JPEG q92 | Photos, color scans |
| **Lossless ★** | 300 dpi | **PNG** | Text, line art, stamps (**default**) |
| Ultra | 400 dpi | JPEG q92 | Zooming into fine detail |

**The default is Lossless, not High**, because for text and line art PNG is not just more accurate
but also **smaller** — measured on the same tiled-invoice page at 300 dpi: PNG 715 KB vs JPEG
999 KB. JPEG is for photos, not for tables.

The catch: photo-like pages (full-page photos, color scans) can reach tens of MB per page as PNG,
so there is a safety valve: **any single page whose PNG exceeds 4 MB is treated as photo-like and
falls back to JPEG for that page only**; the rest stay lossless. The completion message tells you
how many pages fell back — behavior is never changed silently.

### 6. Layer-based file management

Borrowed from GIS layer panels, the narrow list on the left manages sources and results uniformly
as layers:

- **Every result becomes a new layer.** After each merge / watermark / secure export, the output
  PDF is inserted at the **top** of the list and immediately becomes the preview target; existing
  entries are **kept as they are** — never overwritten, never deleted. Result layers carry a
  `● Result` badge.
- **Double-click any layer to make it the preview target**, with the preview refreshing live —
  handy for comparing several PDFs.
- **Layer order is merge order.** Because results sit on top, they also take part in the next
  merge — that is exactly what makes "tile first, watermark second" chain together. Use
  Remove / Clear when you don't want that.

### 7. Printing

The "Print" button at the right of the top bar acts on the **current module's** preview target,
with priority: current preview target → selected list item → first PDF layer (hover the button to
see exactly which file it will print).

Clicking it opens the **standard system print dialog** first (printer / page range / copies) and
only prints after you confirm: the page range is controlled by the dialog, copies are handled by
the system (CUPS), and the app just draws each page centered proportionally into the printable
area, rasterized at up to 300 dpi. The button disables itself while a task is running or when
there is no printable layer.

## Interface previews

**Two preview modes**: File Preview on the left (the PDF as it is), Effect Preview on the right
(the result of the current settings). Changing any setting switches you back to Effect Preview
automatically, so a tweak never looks like it "did nothing".

| File preview + layer list | Effect preview |
| --- | --- |
| ![File preview](assets/界面-图层列表与文件预览.png) | ![Effect preview](assets/界面-效果预览.png) |

**Preview sharpness** is the classic pain point of tools like this: after a 4-up layout, body text
is 3.3 pt, and rendering at 72 dpi leaves it 3 pixels tall on screen — blurry no matter what.
Here the render scale follows the display: render scale = current zoom × display scale factor
(2 on Retina) × 1.35 supersampling, capped at about 432 dpi. Click `+` when you need detail:

| Fit to window (overview) | Zoomed to 150% (detail) |
| --- | --- |
| ![Merge preview](assets/界面-合并预览.png) | ![Zoomed preview](assets/界面-预览放大.png) |

**Narrow windows don't break the layout.** The fully expanded ribbon needs about 1300 px; when
the window is narrower, the ribbon scrolls horizontally as a whole instead of squeezing buttons
into half-truncated labels like `Apply…Export`:

| Narrow window (scrollbar appears) | Scrolled to the export group |
| --- | --- |
| ![Narrow window](assets/界面-窄窗口.png) | ![Narrow window, export group](assets/界面-窄窗口-导出区.png) |

## Run from source

Requires **macOS 11+ and Python 3.9+**.

```bash
git clone https://github.com/liyu253178/pdf-merger-macos.git
cd pdf-merger-macos
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python main.py
```

When run from source, the window icon falls back to `assets/icon-1024.png`, so development runs
don't show a generic placeholder icon either.

## Build from source

Size is a hard requirement for this project. Measured on the author's machine
(Apple Silicon / macOS 26 / Python 3.9):

```text
py2app bundle        378.1 MB
after build_thin     116.1 MB    ← 69% smaller
  ├ whitelist-trim PySide6 modules + slice binaries
  └ all 12 selftest items pass
Release zip           42.7 MB
```

### Step 1: build in a clean virtual environment (the critical step)

**py2app pulls in every package reachable from the current Python environment.**
Measured on a shared venv polluted by other projects, pandas, geopandas, numpy, matplotlib and
fontTools all got bundled — over **200 MB** of dead weight that has nothing to do with PDFs.
This is the number one cause of bundle bloat, ahead of any compiler flag.

```bash
python3 -m venv .venv-build
./.venv-build/bin/pip install PySide6-Essentials pymupdf py2app "setuptools==75.8.0"
```

Two environment notes:

- **`setuptools==75.8.0` is required.** Newer versions removed the `verbose` parameter of
  `spawn()`, and py2app 0.28 then fails with
  `TypeError: Popen.__init__() got an unexpected keyword argument 'verbose'`.
- **Python must be a framework build.** py2app relies on `zlib.__file__`; a static Python build
  compiles zlib in as a builtin module (check with `'zlib' in sys.builtin_module_names`) and fails
  with `AttributeError: module 'zlib' has no attribute '__file__'`. The official python.org
  installers, Homebrew, and macOS's own `/usr/bin/python3` are all framework builds and are safe.

### Step 2: bundle + thin

```bash
./.venv-build/bin/python setup.py py2app -b /tmp/pdfbuild -d /tmp/pdfdist
./.venv-build/bin/python build_thin.py --app "/tmp/pdfdist/PDF 工具箱.app"
```

> Passing `-b` / `-d` keeps build intermediates outside the project, which both avoids polluting
> the working tree and sidesteps environments that protect against bulk deletion inside it.

`build_thin.py` does four things:

1. **Removes redundant Qt resources and unused PySide6 modules** (the bulk of the size:
   `378 MB → 116 MB`).
2. **Slices binaries**: PySide6's macOS wheels are universal2, carrying both x86_64 and arm64
   machine code. Shipping Apple Silicon only, cutting x86_64 saves about 49–52% per file
   (QtWidgets 17.1→8.7 MB, QtGui 12.7→6.4 MB, QtCore 11.1→5.6 MB).
3. **Selftests**: runs `main.py --selftest` to confirm the thinned bundle still imports, renders
   and exports. Comparing sizes without verifying is how you ship a "small but won't open" app.
4. **Size guard**: warns if the thinned bundle exceeds `SIZE_GUARD_MB` (200 MB by default) and
   lists the sizes of `PySide6` / `PySide6/Qt` / `PySide6/Qt/qml` / `pymupdf`. It only warns,
   never fails — sizes drift with PySide6 versions, and an occasional increase isn't necessarily
   wrong, but it must show up in the build log.

Useful flags:

```bash
python build_thin.py --dry-run      # report what would be removed (slicing measured, not estimated)
python build_thin.py --keep-x86     # keep both architectures (doubles the size; not recommended)
```

### Why trimming must use a top-level module whitelist

The `excludes` in `setup.py` **do not work here**. When py2app processes `PySide6.QtCore` from
`includes`, it copies the **entire PySide6 package directory** into the bundle instead of only the
imported modules. PySide6 6.10 splits Qt modules into Essentials and Addons, so Qt3D /
QtWebEngine / QtMultimedia / QtCharts / QtLocation / QtGraphs / QtPdf … — together with their QML
modules, metatypes files and bundled FFmpeg libraries — all end up in the bundle. Measured with
the same source on the same machine:

| Whitelist trimming | Raw size | After thinning |
|---|---|---|
| No (relying on `setup.py` excludes only) | 378 MB | **217 MB** |
| Yes (`KEEP_PYSIDE_MODULES`) | 378 MB | **116 MB** |

The whitelist is exactly the five modules `src/` actually imports
(`QtCore` / `QtGui` / `QtWidgets` / `QtPrintSupport` / `QtSvg`) plus two internal Qt soft
dependencies (`QtDBus` / `QtNetwork`) — under 2 MB combined.

**A whitelist, not a blacklist**: the Addons module list can change with every PySide6 upgrade; a
blacklist miss silently costs a few MB, while a whitelist miss surfaces immediately as an
**import failure** in `--selftest`. For problems that never raise errors and only make things
fatter, failing loudly beats failing silently.

## Project structure

```text
pdf-merger-macos/
├── main.py                 Entry point (includes --selftest)
├── setup.py                py2app configuration (localization declarations, module excludes)
├── build_thin.py           Bundle thinning: whitelist trim + binary slicing + selftest + size guard
├── requirements.txt        Runtime and build dependencies
├── src/
│   ├── i18n.py             UI language: Chinese/English translation table + language setting
│   ├── core/               PDF processing, fully decoupled from the UI
│   │   ├── fonts.py        Chinese font discovery (real-render check + measured subsetting)
│   │   ├── pdf_merger.py   N-up layout engine
│   │   ├── watermark.py    Multi-line watermarks
│   │   ├── watermark_remover.py Watermark removal: detection + precise per-draw Tj/TJ deletion
│   │   ├── page_model.py   Page manager model: insert / reorder / rotate / undo
│   │   ├── secure_export.py Secure export (watermark → rasterize → rebuild) + quality presets
│   │   └── pdf_io.py       Unified saving (font subsetting) and opening (encryption guard)
│   └── ui/
│       ├── main_window.py  Window shell: module switching, scrollable ribbon, print/exit
│       ├── modules.py      Merge / Watermark: ribbon + layer list + preview
│       ├── watermark_remove.py Remove-watermark UI: detection list / check / preview / export
│       ├── page_module.py  Page manager UI: grid / single page / insert / drag / export
│       ├── print_pdf.py    Printing: system print dialog + per-page rasterized drawing
│       ├── ribbon.py       Ribbon widgets (button min width computed from text width)
│       ├── widgets.py      Layer list, preview canvas (zoom/pan/on-demand render scale)
│       ├── icons.py        Inline SVG icons (zero resource files)
│       ├── theme.py        Global stylesheet
│       └── workers.py      Background threads and debouncing
├── assets/
│   ├── pdftoolkit.icns     App icon (generated by tools/make_icon.py)
│   ├── icon-1024.png       Icon source / window icon when running from source
│   ├── lproj/              zh/en localization declarations (decide native panel language)
│   └── 界面-*.png           UI screenshots
├── tests/
│   ├── run_all.sh          Run the whole regression suite in one command
│   ├── test_e2e.py         End-to-end tests (including error boundaries)
│   ├── test_layers.py      Layer / preview / print-target interaction tests
│   ├── test_new_modules.py Regression for remove-watermark / page manager / quit behavior
│   └── make_shots.py       UI screenshots (for eyeballing layout)
└── tools/
    └── make_icon.py        Generate a macOS app icon from any square image
```

## Tests

One command runs the whole regression suite (**no real display needed** — it uses Qt's offscreen
platform). Currently **176 assertions + 12 selftest items, all passing**:

```bash
./tests/run_all.sh        # → ALL TESTS PASSED
```

| Test | Size | Coverage |
| --- | --- | --- |
| `main.py --selftest` | 12 items | Core-path smoke test: UI assembly (layer list / preview modes / print entry), font discovery, N-up layout, layer pinning & preservation, watermarking, **preview sharpness & zoom**, **all four secure-export quality presets**, the print path, printer enumeration, **bundle localization declarations** |
| `tests/test_e2e.py` | 46 items | End-to-end assertions for the four main paths plus error boundaries: complete N-up content; multi-line/angled watermarks with font subsetting; secure export keeps page count/order/size, clears text layer/annotations/links/metadata, cleans the temp dir, **format & size progression across the four presets, photo pages falling back to JPEG**, rotated pages keep their dimensions; readable Chinese error messages for corrupt/missing/encrypted files; print path and page-range clamping |
| `tests/test_layers.py` | 55 items | Interaction behavior: result layers pinned to the top with originals preserved, double-click switches the preview target, page-turn boundaries, fallback after removal, empty-state button disabling, print-target priority, **preview zoom ↔ render-scale linkage**, **ribbon not squashed in narrow windows** |
| `tests/test_new_modules.py` | 75 items | Precise removal of multiple watermarks, keyword mode never deletes images by mistake, dimension notes / 3D drawings preserved; page insert/reorder/rotate/duplicate/undo/export; whole-row checking in the detection list; the process exits after the main window closes |

Run a single suite:

```bash
QT_QPA_PLATFORM=offscreen python tests/test_e2e.py         # end-to-end
QT_QPA_PLATFORM=offscreen python tests/test_layers.py      # interactions
QT_QPA_PLATFORM=offscreen python tests/test_new_modules.py # remove watermark / page manager / exit
QT_QPA_PLATFORM=offscreen python main.py --selftest        # smoke test
```

Regenerate UI screenshots (written to `$TMPDIR/pdftk-shots`):

```bash
QT_QPA_PLATFORM=offscreen python tests/make_shots.py
```

> The selftest must be invoked through **the launcher named after the app**. `Contents/MacOS/`
> also contains a helper `python` executable with different library paths; running it directly
> reports `Library not loaded: @executable_path/../../../../Python3` — a false negative that says
> nothing about the app itself.

## Technical notes

### Preview sharpness: rendering follows the display

The preview once rendered at a fixed 72 dpi — an A4 page is only 595 px wide there, and 3.3 pt
text lands on the canvas as 3 pixels. It is now solved in two layers:

- **Rendering follows the display**: render scale = current zoom × display scale factor (2 on
  Retina) × 1.35 supersampling, capped at about 432 dpi. The criterion is "never render fewer
  pixels than the screen actually needs" — no pointless upscaling either.
- **Zoom in for detail**: `− Fit +` controls, `Ctrl+scroll` or `+` / `-` to zoom continuously,
  `0` back to fit; once zoomed past the canvas, drag to pan. Zoom is based on
  100% = 1 pt per logical pixel, matching common PDF readers.
- Rendering runs on a background thread; zooming, parameter changes and window resizes are
  debounced by 260 ms, and scale changes under 18% don't trigger a re-render, so dragging a
  window never makes the UI stutter.

### Chinese fonts: double verification is mandatory

Most Chinese fonts on macOS ship as `.ttc` collections, which hide three traps:

1. **`fontfile` and `fontname` must both be passed.** Passing only `fontfile` silently falls back
   to Helvetica — all Chinese text disappears and **nothing reports an error**.
2. **Subsetting must be measured.** Some `.ttc` fonts (e.g. Hiragino Sans GB) cannot be subset
   effectively and would embed the entire 18 MB font into the PDF.
3. **Probing must use TextWriter.** Songti (`Songti.ttc`) works under `insert_text` but throws
   `FzErrorUnsupported` under `TextWriter`. Probing down the wrong path means it crashes at
   runtime instead.

So `src/core/fonts.py` test-runs every candidate through the **real rendering path** and measures
the subset size; fonts that don't make the cut are excluded outright.

### UI language: why the file panel was in English

The file chooser behind "Add PDF" is **drawn by macOS AppKit** (`NSOpenPanel` — Qt uses the
native panel on macOS). Its language **does not follow the system language setting; it follows
the languages the app bundle declares support for** — the easiest thing in the world to miss.

py2app by default writes only `CFBundleDevelopmentRegion = English`, with no
`CFBundleLocalizations` and no `.lproj` at all. macOS therefore concludes the app **supports
English only**, and switches AppKit's own UI (open/save panels, their buttons and sidebars) to
English along with it. The symptom: the app's main window is in Chinese, but clicking "Add PDF"
pops up an all-English folder window.

> Qt's own translation files can't help here. `qt_zh_CN.qm` only covers widgets Qt draws itself;
> with a native panel, those strings never pass through Qt.

The fix is to complete both declarations in the `plist` in `setup.py` and ship real `.lproj`
directories:

```python
"CFBundleDevelopmentRegion": "zh_CN",          # fall back to Chinese when nothing matches
"CFBundleLocalizations": ["zh-Hans", "zh_CN", "en"],
```

`CFBundleLocalizations` is the authoritative source and `.lproj` directories are the traditional
recognition mechanism — providing both is the most robust. Details: use `zh_CN` rather than
`zh-Hans` for `CFBundleDevelopmentRegion` (older systems only recognize the region form); write
`InfoPlist.strings` as **UTF-16LE with BOM** (the traditional format every version recognizes —
plain UTF-8 is silently ignored on some systems); and the product name is **not translated** —
localization here is about the system panels' language, not the brand.

The in-app interface language is a separate mechanism: all UI strings go through `src/i18n.py`
(Chinese source text as the key, an English table alongside), the choice is stored in QSettings,
and the app rebuilds its interface in the chosen language on the next launch.

`main.py --selftest` has an item dedicated to the bundle declarations. It belongs to the same
class of problem as the icon check: **things that go missing without any error**, visible only to
the eye — so they have to be caught at build time.

### App icon: not just the source image converted to icns

A macOS app icon is not a square image — it is a **squircle with transparent padding**.
Apple's icon grid places an 824×824 rounded square on a 1024×1024 canvas. Dropping a plain square
image into the Dock makes it look a size larger than the neighboring system icons, with four
jarring right-angle corners.

```bash
python tools/make_icon.py <any square image> --out-dir assets --name pdftoolkit
```

The rounded corner is sampled from the superellipse `|x/a|^5 + |y/a|^5 = 1` — a common
approximation of Apple's continuous corners that looks closer to the original than a plain
rounded rectangle — with antialiasing throughout. One run produces all 10 sizes (16 → 1024,
including every `@2x`).

`build_thin.py`'s acceptance gate **additionally verifies the icon really made it into the
bundle** (both `CFBundleIconFile` in `Info.plist` and the actual `.icns` under `Resources/`) —
the icon is the textbook example of "goes missing without any error".

<img src="assets/图标-各尺寸预览.png" width="460" alt="Icon size previews">

> The source image used for the current icon is 300×300 while `.icns` goes up to 1024 — the large
> sizes are interpolated from a small image. That looks fine at Dock sizes, but Launchpad /
> large Finder icons will look soft. For a sharper result, rerun the command above with a
> 1024×1024 source.

## FAQ

**Q: The merged text is too small to read?**
Click `+` in the preview to zoom, or hold `Ctrl` and scroll. When exporting, use the Lossless
preset (the default) rather than Standard.

**Q: Why did my file get so big after Secure Export?**
That is the inherent cost of turning pages into images. For a smaller file, drop to Standard
(200 dpi), or use High (JPEG is far more efficient for photo-like content).

**Q: Why can't I search the text after Secure Export?**
That is the point of the feature: Secure Export removes the text layer so content can neither be
copied nor searched. If you need the text layer, skip this feature and just merge.

**Q: Why does Remove Watermark do nothing on my scans?**
Remove Watermark only handles separable text, annotation and standalone image objects inside the
PDF. In a scan, the watermark is already burned into the pixels and fused with the content; this
tool does no OCR and no full-page repainting, so it deliberately leaves scans alone.

**Q: Could keyword-based removal delete a 3D axonometric drawing or photo in my drawings?**
No. Keyword mode only matches text and annotations; image objects are skipped. In auto-detect
mode, only standalone image objects are handled — an image is never deleted just for sitting near
a text watermark. You can also verify page by page in the "after removal" preview before
exporting.

**Q: Does the app keep running in the background after I close the window?**
No. Closing the main window explicitly ends the Qt event loop and exits the process; if the Page
Manager has unexported changes, a confirmation dialog appears first, and cancelling keeps the
window open.

**Q: Why isn't the watermark font Microsoft YaHei?**
macOS does not ship Microsoft YaHei by default; it usually arrives with Microsoft Office. The app
falls back automatically to system fonts such as PingFang, and every candidate font in the UI is
labeled with its measured embedded size.

**Q: Double-clicking the app says "cannot verify the developer"?**
The bundle carries no Apple Developer signature. In Finder, **right-click the app → Open**, then
click "Open" once more in the dialog.

**Q: Is there an Intel Mac version?**
The current release package is arm64. Intel Macs need a build from source, keeping both
architectures with `build_thin.py --keep-x86` (or by skipping the thinning step).

**Q: Does the app upload the files I process anywhere?**
No. Everything is processed locally; the app contains no networking code.

## Version info

| Item | Value |
|---|---|
| Version | **3.1.0** |
| Bundle Identifier | `com.local.pdftoolkit` |
| Build product | `PDF 工具箱.app`, ~115 MB, arm64 |
| Release package | `PDF-Toolbox-v3.1.0-macOS-arm64.zip`, 42.7 MB |
| Selftest | All 12 items passing |
| Regression tests | All 176 assertions passing |
| Dependencies | PySide6-Essentials ≥ 6.6, PyMuPDF ≥ 1.24, py2app ≥ 0.28 (build only) |

## License

The project's own code is **MIT** — see [LICENSE](LICENSE).

**Mind the dependency license, though**: the PDF engine
[PyMuPDF](https://github.com/pymupdf/PyMuPDF) is **AGPL-3.0**, which is copyleft — distributing
software based on it requires open-sourcing the distribution (or buying a commercial license).
For closed-source commercial distribution, replace the PDF operations in `src/core/` with a
permissively licensed implementation (e.g. [pikepdf](https://github.com/pikepdf/pikepdf),
MPL-2.0) or use [qpdf](https://github.com/qpdf/qpdf) (Apache-2.0).
