# Aplikasi mudah alih, AI, POS, alat dan peraturan kerja — pengajaran dari kerja sebenar
> Edisi umum: nama pelanggan, orang dan pelayan dibuang. Sahkan keadaan semasa sebelum bertindak.


## Flutter / aplikasi mudah alih

### Aplikasi Flutter lama tak boleh dibina pada Flutter 3.44.4: resipi pemodenan
- **Gejala:** Ralat berantai semasa membina aplikasi Flutter lama (dibina dengan toolchain lama).
- **Punca:** `font_awesome_flutter` 10.x mewarisi `IconData` yang kini `final`; plugin jni perlu NDK lebih baharu; Kotlin 2.1.0 ranap semasa kompil `google_maps_flutter_android` ("source must not be null").
- **Solusi:** (1) `flutter pub get` + `xattr -dr com.apple.quarantine <appdir>`; (2) `font_awesome_flutter` → 11.0.0, tukar `IconData`→`FaIconData`, `Icon()`→`FaIcon()`; (3) `ndkVersion "28.2.13676358"`; (4) Gradle wrapper → 8.14; (5) AGP 8.11.1 + Kotlin 2.2.20 dalam `android/settings.gradle`.
- **Sahkan:** `flutter run -d emulator-5554 --debug`; aplikasi dilancar dan bersambung ke backend.
- **Sumber:** pustaka pengajaran

### `compileSdkVersion` peringkat app diabaikan: cari override di root build.gradle
- **Gejala:** Bina masih guna "android-35" walaupun `compileSdkVersion 36` di `app/build.gradle`, `flutter clean` dan bunuh GradleDaemon (3 cubaan gagal).
- **Punca:** `android/build.gradle` di root ada `subprojects { afterEvaluate { project.android { compileSdkVersion 35 } } }` yang memaksa nilai itu ke semua subprojek. androidx.core/activity/browser 1.18+ perlu compileSdk 36.
- **Solusi:** naikkan override di root daripada 35 ke 36 (dengan JDK 21).
- **Sahkan:** semua aplikasi menghasilkan APK debug.
- **Sumber:** pustaka pengajaran

### Sumber dari zip: gradlew "operation not permitted" (macOS)
- **Gejala:** gradlew gagal pada projek yang diekstrak dari zip muat turun.
- **Punca:** atribut kuarantin macOS.
- **Solusi:** `xattr -dr com.apple.quarantine <projek>`. Jika toolchain Flutter global sudah lengkap, jangan pasang semula; Android Studio tidak diperlukan.
- **Sahkan:** `flutter doctor` hijau; bina berjaya.
- **Sumber:** pustaka pengajaran

### Simulator iOS "no eligible destination"
- **Gejala:** Tiada destinasi simulator yang layak untuk bina iOS.
- **Punca:** Xcode 26.6 memerlukan runtime iOS 26.5; hanya 26.4 terpasang.
- **Solusi:** `xcodebuild -downloadPlatform iOS` (~8.5 GB), kemudian cipta simulator pada runtime iOS-26-5.
- **Sahkan:** aplikasi berjaya dilancar pada simulator (menu dan skrin utama dipaparkan). Cara pengesahan terperinci tidak direkod dalam sumber.
- **Sumber:** pustaka pengajaran

### Menu aplikasi kosong "No Item Available": branch id statik lapuk
- **Gejala:** Skrin menu kosong walaupun item wujud.
- **Punca:** Header HTTP menggunakan `Server.branchId='0'` yang statik apabila skrin bertapis cawangan dimuat sebelum `Server.initBranch()` (yang hanya dijalankan di home/branch view). Backend menapis ikut header `x-branch-id`; nilai 0 mengecualikan semua item.
- **Solusi:** baca `GetStorage().read('branch_id')` terus dalam pembina header.
- **Sahkan:** menu memaparkan item di emulator terhadap backend sebenar.
- **Sumber:** pustaka pengajaran

### "Kemas kini web tak masuk app": aplikasi membaca backend lain
- **Gejala:** Menu yang dikemas kini di web tidak muncul dalam aplikasi pelanggan.
- **Punca:** Terdapat dua pemasangan berasingan (produksi dan staging, pangkalan data berlainan); aplikasi live meng-hardcode baseUrl staging (disahkan daripada strings `libapp.so`). Bukan masalah cache.
- **Solusi:** penyelesaian bersih ialah menukar baseUrl dalam sumber Flutter dan mengeluarkan versi baharu. Tampalan proxy staging→produksi boleh dibuat tetapi berisiko dan perlu kelulusan.
- **Sahkan:** bandingkan cap masa item di kedua-dua pangkalan data; semak log trafik staging untuk user-agent aplikasi.
- **Sumber:** pustaka pengajaran

### Muat naik AAB ke Play Console melalui agen: had 10 MB
- **Gejala:** Agen tidak dapat memuat naik AAB 77 MB.
- **Punca:** `file_upload` sambungan pelayar terhad kepada 10 MB; kawalan desktop tidak boleh menyentuh dialog fail natif pelayar.
- **Solusi:** agen memandu Play Console; pemilik hanya memilih fail dalam dialog natif (salin AAB ke Desktop). Agen tidak memasukkan kata laluan atau 2FA kedai aplikasi. Bina iOS: ralat "No Account for Team" selesai selepas pemegang akaun log masuk ke Xcode, kemudian `flutter build ipa --release --export-method app-store`.
- **Sahkan:** versi baharu live dan boleh dipasang.
- **Sumber:** pustaka pengajaran

### Pelbagai gotcha aplikasi
- **Peraturan:** (a) Jika medan baki mata wang sudah mengandungi "RM", jangan tambah awalan lagi (jadi "RMRM"). (b) Papan kekunci lembut emulator: `adb shell settings put secure show_ime_with_hard_keyboard 1`. (c) Folder `build/` (kunci APK terbenam) mencetuskan positif palsu pada gate pengesan rahsia → `flutter clean` sebelum commit. (d) Ciri yang di-commit selepas binaan kedai tidak sampai kepada pengguna sehingga keluaran baharu dibuat.
- **Sebab:** ditemui semasa UAT emulator.
- **Sumber:** pustaka pengajaran

### Modul baharu vs sambung modul lama; dry-run sebelum live (sistem POS)
- **Gejala:** Satu modul terputus selepas deploy; modul lain mula dibina sebagai sambungan modul sedia ada dan terpaksa diundur.
- **Punca:** URL kebenaran tidak sama dengan slug menu; sempadan modul tidak diputuskan sebelum menulis kod.
- **Solusi:** lakukan dry-run log masuk dan bina menu untuk setiap peranan sebelum live; putuskan sempadan modul dahulu; semakan silang oleh pihak bebas menangkap race condition (dibaiki dengan `lockForUpdate`).
- **Sahkan:** dry-run untuk semua peranan (20 peranan) lulus + pengesahan pengguna.
- **Sumber:** pustaka pengajaran


## POS / pencetak terma

### Resit RawBT bercantum/berselerak: newline dibuang dari URL
- **Gejala:** Baris resit bercantum ("4.00Item 2"); disangka masalah saiz fon.
- **Punca:** `window.location.href = 'rawbt:' + text` — pelayar membuang `\n` daripada URL; pencetak kemudian hard-wrap sendiri.
- **Solusi:** `window.location.href = 'rawbt:base64,' + btoa(unescape(encodeURIComponent(text)))`.
- **Sahkan:** cetakan ujian sebenar oleh pemilik; probe node "0 baris > W".
- **Sumber:** pustaka pengajaran

### Pencetak 58mm: dua fon perkakasan sahaja
- **Gejala:** Permintaan "saiz fon 11" tidak boleh dipenuhi.
- **Punca:** ESC/POS hanya ada Font A 12×24 (`ESC M 0`, ~32 lajur) dan Font B 9×17 (`ESC M 1`, ~42 lajur) + pengganda integer `GS ! n`.
- **Solusi:** W=32 menggunakan Font A; setiap medan pada baris sendiri; wrap pada sempadan perkataan; alamat panjang ke blok bawah. Saiz tersuai = render teks menjadi imej raster. Untuk pencetak ber-IP, cetak di sisi pelayan (mike42/escpos-php → port 9100) lebih stabil.
- **Sahkan:** tiada baris melebihi W.
- **Sumber:** pustaka pengajaran

### Resit cetak "undefined": kunci API tak sepadan
- **Gejala:** Resit mencetak 'undefined' dan header generik.
- **Punca:** API menghantar kunci item `qty` dan header `merchant_name`; frontend membaca `quantity` dan `header`.
- **Solusi:** fallback di frontend: `i.qty ?? i.quantity`, `r.merchant_name || r.header`.
- **Sahkan:** cetak semula resit sebenar dan semak tiada 'undefined' (pengesahan tidak direkod dalam sumber).
- **Sumber:** pustaka pengajaran


## AI / LLM dalam produk

### Menala system prompt: satu peraturan satu masa
- **Peraturan:** setiap peraturan baharu diuji (tinker → produksi) sebelum yang seterusnya; uji dalam thread BAHARU. Peraturan "jangan dakwa ingatan pada giliran 1" boleh terlebih-pakai sehingga menafikan ingatan pada giliran 5 — bezakan peringkat sesi daripada peringkat thread.
- **Sebab:** peraturan baharu menyebabkan over-correction; sejarah thread yang sudah tercemar tidak boleh dibetulkan oleh peraturan yang fokus.
- **Sumber:** pustaka pengajaran

### Penjelasan AI atas permintaan + cache: satu panggilan API seumur soalan
- **Gejala:** Penjanaan penjelasan pukal untuk ratusan ribu soalan (466K) dibatalkan kerana kos terlalu tinggi; corak atas-permintaan dipilih.
- **Punca:** kos pukal jauh melebihi keperluan sebenar (hanya soalan yang dijawab salah oleh pelajar memerlukan penjelasan, dan penjelasan yang pernah dijana dikekalkan).
- **Solusi:** butang hanya muncul bila jawapan salah DAN tiada penjelasan daripada guru (`!checkResult?.is_correct && !checkResult?.explanation`); endpoint POST menyemak jadual cache, memanggil model, menyimpan hasil ke jadual cache DAN ke lajur penjelasan soalan, lalu memulangkan `{cached, explanation}`. Pelajar seterusnya menerima `explanation` terus dari pangkalan data dan butang tersorok.
- **Sahkan:** yang direkod: kompil Blade bersih, kiraan rentetan dalam fail dikompil, fail sandaran wujud, cache view dikosongkan + lsphp dimulakan semula. Ujian pelajar kedua / `cached: true` tidak direkod dalam sumber.
- **Sumber:** pustaka pengajaran

### Pengesahan dokumen dengan model vision
- **Gejala:** tidak direkod sebagai insiden; sumber menyenaraikan "Known Gotchas" bagi corak ini.
- **Punca:** (gotcha) model mengambil imej terus dari URL, jadi URL fail mesti boleh dicapai awam; PDF tidak disokong secara natif; tanpa mod JSON, respons boleh bercampur markdown.
- **Solusi:** gunakan `Storage::disk('public')->url()` (symlink awam mesti ada); jika fail di belakang auth, guna base64 `data:image/jpeg;base64,...`. PDF: kini dikawal sebagai ralat ('image formats only'); rancangan masa depan ialah `pdftoppm -png -f 1 -l 1 file.pdf page` kemudian hantar PNG (belum dibuat). Gunakan `response_format: { type: 'json_object' }`; temperature 0.1; hasil dihantar dari `modalContent` ke `action` Filament melalui session berkunci `ai_verify_{context}_{record_id}`. Tandakan `verified` hanya jika `doc_type_match && legible && authentic_signals && confidence >= 0.8`.
- **Sahkan:** tidak direkod dalam sumber.
- **Sumber:** pustaka pengajaran

### Fine-tune tempatan di Mac M4 16GB
- **Gejala:** Output berulang dan tidak koheren; muat turun HF tersekat; Ollama `unknown data type: U32`.
- **Punca:** data latihan dikikis yang panjang; Xet tanpa auth; Ollama tidak boleh mengimport safetensors MLX 4-bit.
- **Solusi:** gunakan MLX-LM (Unsloth hanya untuk NVIDIA), venv python 3.12; ~50 contoh tulisan tangan yang pendek dan konsisten + pilih checkpoint dengan val-loss terbaik; `HF_HUB_DISABLE_XET=1`; fuse ke asas bf16 kemudian GGUF melalui llama.cpp. Fine-tune membentuk tingkah laku; fakta datang daripada RAG.
- **Sahkan:** output koheren pada checkpoint terbaik.
- **Sumber:** pustaka pengajaran

### Terjemahan dokumen panjang oleh sub-agen
- **Gejala:** Terjemahan 10,305 perkataan sekali gus tersekat pada watchdog 600s.
- **Punca:** satu tugasan terlalu besar.
- **Solusi:** pecahkan kepada 4 bahagian ikut sempadan seksyen, 4 penterjemah selari dengan satu fail glosari dikunci (100+ istilah).
- **Sahkan:** setiap bahagian siap dalam 200–260s.
- **Sumber:** pustaka pengajaran


## Alat, kredensial, Cloudflare Worker

### Deploy Cloudflare Worker dari sumber yang salah
- **Gejala:** Deploy dari folder umpan keluar beberapa minit: 5 KV binding terbuang dan `/install` jadi 410; diundur dengan `wrangler rollback`.
- **Punca:** dua lineage sumber wujud di cakera; repo tidak dijejak git.
- **Solusi:** `wrangler versions view <live-id>` (bilangan KV binding mesti sepadan dengan `wrangler.toml`); render `installScript()` dan byte-diff dengan `curl /install` live. Jangan percaya tarikh fail (mtime Mac ikut UTC+8, senarai deploy ikut UTC).
- **Sahkan:** byte-diff sifar + tandatangan binding sepadan.
- **Sumber:** pustaka pengajaran

### MCP gagal sambung kerana rekod DNS subdomain hilang
- **Gejala:** `claude mcp list` → pelayan MCP tersuai ✗.
- **Punca:** subdomain tersuai tiada rekod A/CNAME; zon induk OK.
- **Solusi:** hala terus ke URL `workers.dev` (`claude mcp remove` + `claude mcp add-json ... -s user`). Berkaitan: wrapper natif `claude` dengan symlink rosak di pelayan → `npm install -g @anthropic-ai/claude-code`.
- **Sahkan:** `claude mcp list` semua ✓.
- **Sumber:** pustaka pengajaran

### `/rewind` tidak menjejak Bash dan pangkalan data
- **Peraturan:** `/rewind` hanya untuk suntingan Edit/Write dalam sesi. Perubahan melalui Bash (`rm`/`mv`/`cp`) dan pangkalan data tetap memerlukan `.bak`/Git/binlog/mysqldump. Jangan buang auto-backup pra-suntingan.
- **Sebab:** titik buta `/rewind` tepat di tempat bahaya sebenar.
- **Sumber:** pustaka pengajaran

### API senarai Worker terhad 200 tanpa offset
- **Gejala:** Hanya ~445 daripada 607 entri boleh diambil.
- **Punca:** `limit` dihadkan 200, tiada offset/cursor.
- **Solusi:** sementara: query per-domain; kekal: tambah `offset` + `has_more`.
- **Sahkan:** jumlah entri unik (137 selepas tampalan, berbanding 115).
- **Sumber:** pustaka pengajaran

### Bot Telegram: satu polling per token; tampalan pakej npx
- **Gejala:** Selepas menampal pengendali suara ke dalam pakej bot dan memulakannya semula, mesej suara tidak pernah muncul dalam log debug / tidak sampai ke tampalan.
- **Punca:** tidak dipastikan. Kedua-dua salinan `channel.js` ditampal (npm-global dan salinan cache npx yang benar-benar berjalan); syak: pakej menapis peristiwa suara di lapisan lebih tinggi ATAU aras log debug menyembunyikannya.
- **Solusi:** tampalan diundur bersih (fail `.bak` dipulihkan). Pengajaran: daemon menjalankan `npx --yes <pkg>@latest`, jadi tampalan mesti dikenakan pada `~/.npm/_npx/<hash>/node_modules/<pkg>/` (hash berubah bila auto-kemas kini); Telegram Bot API membenarkan satu polling per bot, jadi pengendali suara berasingan tidak boleh menggunakan token yang sama; Whisper API menerima OGG terus (tanpa ffmpeg) dan skrip transkripsi berdiri sendiri berfungsi.
- **Sahkan:** tidak selesai — jambatan suara tertunda selepas 3 pendekatan (bot Python tersuai / UI web / cuba semula pendekatan sedia ada).
- **Sumber:** pustaka pengajaran


## Projek lain

### WordPress digodam: tandatangan + pembersihan
- **Gejala:** `index.php` diganti malware 290KB; webshell dalam `wp-admin/`; plugin liar bernama rawak.
- **Punca:** vektor masuk tidak direkod.
- **Solusi:** tandatangan carian: aritmetik `chr((N)+(M))`, kelas `Wrapper*`, rentetan `fxx-wp-mall`. 11 fail dipadam, fail teras WP dipulihkan, snapshot bukti disimpan. Susulan: tukar semua kata laluan, keraskan `wp-reset`/`fileorganizer`, aktifkan 2FA.
- **Sahkan:** imbas semula dengan corak yang sama → 0.
- **Sumber:** pustaka pengajaran

### E-mel plugin: From Gmail melalui SMTP domain sendiri
- **Gejala:** risiko e-mel masuk Spam.
- **Punca:** From `@gmail.com` dihantar dari pelayan SMTP domain lain — SPF/DKIM tidak sejajar (DMARC).
- **Solusi:** disyorkan: From menggunakan alamat domain sendiri + Reply-To Gmail.
- **Sahkan:** SMTP menerima hantaran; kebolehsampaian ke peti masuk belum disahkan.
- **Sumber:** pustaka pengajaran

### Plugin keahlian WordPress: padam separuh dan kata laluan tersembunyi
- **Gejala:** Daftar semula dengan e-mel yang sama disekat; ahli yang didaftar secara luar talian tidak boleh log masuk.
- **Punca:** `ajax_delete_member` hanya memadam baris jadual ahli tertunda (rekod `wp_users` tinggal sebagai 'zombie' dan disekat oleh `email_exists()`); `ajax_offline_register` mencipta wp_user dengan kata laluan rawak yang tidak pernah didedahkan kepada admin atau ahli.
- **Solusi:** padam berantai (`wp_delete_user` atau imbasan yatim ikut e-mel, `delete_user_meta`, `delete_option` kata laluan sementara, baris tertunda). Tambah medan kata laluan pilihan + kotak semak hantar e-mel alu-aluan + dialog kejayaan yang memaparkan kelayakan dengan butang salin.
- **Sahkan:** respons padam memulangkan `cleanup:{pending_row, wp_user, usermeta_membernum, temp_pass}`; dua wp_user yatim dipadam melalui REST dan e-mel direkod 'FREE for re-registration'. Ujian daftar semula sebenar tidak direkod dalam sumber.
- **Sumber:** pustaka pengajaran

### CloudOnex/Smarty 5: URL berganda `?ng=?ng=`
- **Gejala:** Pautan plugin rosak (berlaku dua kali).
- **Punca:** bila `url_rewrite=0`, `U` / `{$_url}` SUDAH mengandungi `?ng=`.
- **Solusi:** gunakan `{$_url}path/action`. Smarty 5: `abs()` bukan modifier; array asosiatif sebaris tidak disokong dalam foreach. Menu sisi: slot berindeks integer — tambah, jangan timpa.
- **Sahkan:** grep HTML untuk `ng=?ng=` → 0.
- **Sumber:** pustaka pengajaran

### MySQL CLI dan data bukan Latin; endpoint sunting menimpa konfigurasi
- **Gejala:** Sisipan bukan Latin menjadi UTF-8 berkod ganda; ujian endpoint sunting merosakkan konfigurasi penuh.
- **Punca:** CLI `mysql` tanpa `--default-character-set=utf8mb4`; ujian menimpa konfigurasi dengan `{"test":1}`.
- **Solusi:** CLI `mysql` MESTI menggunakan `--default-character-set=utf8mb4` untuk sisipan bukan Latin; jangan sekali-kali menimpa dengan `{"test":1}` — sentiasa hantar payload penuh dengan satu medan diubah.
- **Sahkan:** tidak direkod dalam sumber.
- **Sumber:** pustaka pengajaran


## Peraturan kerja

### Jangan isytihar "COMPLETE" tanpa aliran kerja sebenar + ujian
- **Peraturan:** "siap" memerlukan aliran pengguna yang boleh di-walkthrough, ujian baharu untuk kerja baharu, dan semakan akses.
- **Sebab:** 16 commit + brief + laporan mengisytiharkan satu fasa siap sedangkan hanya 1 daripada 11 skrin wireframe ada aliran sebenar, 0 ujian baharu, hotfix diperlukan dalam 30 minit, dan `canAccess()` tiada. Pemilik menegur bahawa kerja sebegini merosakkan reputasi.
- **Sumber:** pustaka pengajaran

### Reka bentuk lalai framework bukan keadaan boleh-hantar
- **Peraturan:** halaman berhadapan pengguna tidak dihantar dengan gaya lalai Filament/Bootstrap; "fungsi dulu, kemas kemudian" dilarang.
- **Sebab:** pengguna menganggap pembangun tidak memahami keperluan jika paparan terlalu hambar dan plain.
- **Sumber:** pustaka pengajaran

### Baca sistem sedia ada sebelum bina; jangan sentuh fail WIP orang lain
- **Peraturan:** semak domain/aplikasi sedia ada dan skema sebelum menyentuh produksi; jalankan `git status --short` dahulu — fail yang sudah diubah orang lain ialah zon larangan, bina fail baharu dalam namespace sendiri.
- **Sebab:** ~3 jam terbuang membina aplikasi yang salah di domain yang salah (undur penuh).
- **Sumber:** pustaka pengajaran

### Label "LIVE" hanya untuk data yang disahkan
- **Peraturan:** sahkan fetch sebenar memulangkan 200 + bait sah sebelum melabel LIVE; jika tidak, label SIMULATED dan senaraikan asal-usul data (LIVE/EMBEDDED/PENDING).
- **Sebab:** pemilik menangkap dakwaan "LIVE" sedangkan jubin peta memulangkan 404 secara senyap.
- **Sumber:** pustaka pengajaran

### Jangan isi placeholder dengan data peribadi tanpa izin
- **Peraturan:** jangan auto-isi placeholder dalam pakej edaran dengan butiran peribadi.
- **Sebab:** versi yang membocorkan data berada di CDN ~35 minit sebelum digosok (7 destinasi dibersihkan). Rahsia yang ditampal dalam sembang juga perlu diputar.
- **Sumber:** pustaka pengajaran

### Pengasingan projek dan kandungan sulit
- **Peraturan:** kandungan pelanggan atau tender lain tidak diletak pada domain projek sensitif (cth. perbankan); rujukan domain yang tidak berkaitan dikeluarkan daripada bahan pitch; kandungan bercop SULIT/komersial tidak diletak pada URL awam (guna gerbang token `hash_equals`); dapatkan dokumen sumber vendor sebelum menulis nasihat teknikal.
- **Sebab:** kandungan tender dipindah keluar daripada domain bank atas permintaan; maklum balas pelanggan memaksa pemisahan pecahan awam/peribadi.
- **Sumber:** pustaka pengajaran

### Pengesahan-diri ada siling; perlukan mata luar
- **Peraturan:** kerja berisiko tinggi disemak oleh pihak bebas (model keluarga lain / skrip mekanikal / manusia); nyatakan kekurangan (✗) pada kerja sendiri sebelum pengguna menemuinya.
- **Sebab:** ejen yang hanyut tidak boleh mengesan hanyutannya sendiri; semakan silang menangkap race condition yang terlepas; indeks memori yang terpotong pada 200 baris menyebabkan pengajaran lama tidak dimuat.
- **Sumber:** pustaka pengajaran
