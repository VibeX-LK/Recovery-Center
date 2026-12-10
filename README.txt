CRYPT14 Local Tool — V1.0

Open crypt14.html in a modern Chrome or Edge browser on your own PC. If file://
is not a secure context in your browser, serve only this folder on localhost:
  py -m http.server 8080 --bind 127.0.0.1
Then open http://127.0.0.1:8080/crypt14.html.
Do not deploy alongside any cloud upload or third-party scripts; keep keys local.

Choose an authorized .crypt14 backup and its matching key. Check the ownership /
permission checkbox, then click Decrypt database. Download the output locally.
The tool never asks for a phone number, account credentials or cloud permission.
There are no network requests in its application code; the CSP blocks connect-src.

Sample test: use sample/sample.db.crypt14 and sample/sample.key. These are generated
synthetic fixtures; they contain no real WhatsApp or customer data. The output is
an SQLite database containing a single synthetic message, not a WhatsApp export.

Supported: protobuf CRYPT14 header, canonical Java byte-array 158-byte key file,
131-byte key payload, or raw 32-byte AES key. Authenticated AES-256-GCM decryption,
with or without trailing checksum; zlib, raw SQLite or ZIP output signature.
Input limit 128 MiB, decompressed limit 256 MiB. Authentication tags are checked;
the legacy MD5 footer is not independently checked. The SQLite / ZIP signature
check is not a full database or archive integrity check. Older or unusual formats
may be rejected; CRYPT12 and CRYPT15 are not supported. No missing-key recovery,
chat viewer, or deleted-message recovery. Open DB in a trusted local SQLite viewer.

Tests: Node.js 22 WebCrypto core tested against independently generated Python
AES-GCM fixtures: byte-exact SQLite output (3 variants), wrong key rejection,
ciphertext tamper rejection, ZIP output signature. Browser end-to-end test blocked
by environment browser policy; real WhatsApp backup compatibility unverified.

Format references (independent JavaScript implementation):
https://github.com/ElDavoo/wa-crypt-tools
https://github.com/ElDavoo/wa-crypt-tools/blob/main/proto/backup_prefix.proto
https://github.com/ElDavoo/wa-crypt-tools/blob/main/proto/C14_cipher.proto
