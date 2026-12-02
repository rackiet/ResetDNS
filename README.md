# ResetDNS

Utilitas Windows untuk membersihkan cache DNS lokal melalui satu file batch. ResetDNS menjalankan `ipconfig /flushdns`, meminta hak Administrator melalui User Account Control (UAC) jika diperlukan, lalu menampilkan status hasilnya.

**Penulis:** [rackiet](https://github.com/rackiet)

## Kegunaan

ResetDNS membantu saat Windows masih menyimpan hasil pencarian DNS yang sudah tidak berlaku, misalnya setelah perubahan alamat server atau aktivasi domain baru. Cache tersebut dapat berupa alamat IP lama maupun jawaban bahwa suatu domain belum ditemukan (*negative DNS cache*).

Fitur utama:

- Permintaan hak Administrator otomatis melalui UAC.
- Konfirmasi keberhasilan berdasarkan kode keluar `ipconfig`.
- Pesan kesalahan jika operasi gagal atau permintaan UAC dibatalkan.
- Mode terminal tanpa jeda dan bantuan bawaan.
- Menggunakan komponen bawaan Windows, tanpa instalasi dependensi tambahan.

## Persyaratan

- Windows 10 atau Windows 11.
- Windows PowerShell bawaan tersedia.
- Akses Administrator atau kredensial Administrator untuk menyetujui UAC.

## Penggunaan

### Melalui File Explorer

1. Simpan `RESETDNS.bat` di komputer, atau unduh repositori ini sebagai ZIP lalu ekstrak.
2. Klik dua kali `RESETDNS.bat`.
3. Jika dialog UAC muncul, pilih **Yes**. Windows dapat meminta kredensial Administrator.
4. Tunggu pesan **`[BERHASIL] Cache DNS Windows sudah dibersihkan.`**
5. Buka kembali situs yang sebelumnya bermasalah, lalu tekan tombol apa saja untuk menutup jendela ResetDNS.

### Melalui terminal

Buka terminal di folder tempat file berada, kemudian jalankan:

```powershell
.\RESETDNS.bat
```

Untuk selesai tanpa menunggu penekanan tombol:

```powershell
.\RESETDNS.bat /nopause
```

Opsi `/nopause` hanya menghilangkan jeda di akhir. Persetujuan UAC tetap diperlukan apabila terminal belum berjalan sebagai Administrator.

Untuk menampilkan bantuan:

```powershell
.\RESETDNS.bat /help
```

## Cara kerja

1. Skrip memeriksa apakah terminal memiliki hak Administrator.
2. Jika sudah, skrip menjalankan `ipconfig /flushdns` secara langsung. Jika belum, PowerShell meminta Windows menjalankan **hanya perintah pembersihan tersebut** dengan hak Administrator melalui UAC.
3. Skrip menunggu proses selesai dan membaca kode keluarnya untuk menentukan status berhasil atau gagal.

Operasi jaringan yang dijalankan adalah:

```bat
ipconfig /flushdns
```

Operasi ini membersihkan cache DNS pada komputer. Pengaturan server DNS, koneksi VPN, dan konfigurasi domain tetap seperti sebelumnya. Restart komputer tidak diperlukan untuk menjalankan pembersihan ini.

## Kode keluar

Kode keluar dapat diperiksa melalui `$LASTEXITCODE` di PowerShell atau `%ERRORLEVEL%` di Command Prompt.

| Kode | Arti |
| --- | --- |
| `0` | Cache berhasil dibersihkan, atau bantuan berhasil ditampilkan. |
| `1` | Operasi gagal, termasuk jika PowerShell tidak tersedia. |
| `2` | Permintaan UAC dibatalkan. |
| `3` | Argumen tidak valid. |

## Jika situs masih belum bisa diakses

Pesan berhasil berarti **cache DNS Windows sudah dibersihkan**. Pesan tersebut bukan pemeriksaan ketersediaan situs.

- **Browser masih memakai hasil lama:** tutup dan buka kembali browser, kemudian coba akses situs lagi.
- **DNS VPN atau ISP masih menyimpan jawaban lama:** tunggu hingga masa cache (*TTL*) habis. Cache pada server tersebut tidak dapat dibersihkan dengan perintah lokal ini.
- **Domain baru atau DNS baru diubah:** beberapa resolver dapat memperbarui hasil pada waktu yang berbeda. Pastikan record DNS dan nameserver sudah benar.
- **Operasi gagal:** baca pesan kesalahan, pastikan UAC disetujui, atau jalankan file melalui **Run as administrator**. Pada perangkat yang dikelola organisasi, hubungi Administrator jika kebijakan perangkat membatasi operasi tersebut.

Kesalahan konfigurasi DNS, sertifikat HTTPS, maupun server situs perlu ditangani sesuai penyebabnya.

## Referensi

- [Microsoft Learn: ipconfig](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/ipconfig)
- [Microsoft Learn: Start-Process](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process?view=powershell-5.1)
- [Cloudflare: Newly created record still does not resolve](https://developers.cloudflare.com/dns/troubleshooting/dns-issues/#newly-created-record-still-does-not-resolve)
