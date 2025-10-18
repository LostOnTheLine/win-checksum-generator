# Win Checksum Generator

A drag-&-drop & right-click friendly Windows batch script for generating checksum files (`.md5`, `.sha256`, `.sfv`, etc.) for any file, with support for advanced algorithms if extra tools are present.

**Features:**
- Drag-&-drop files onto the script for instant checksum file generation
- Supports right-click context menu integration
- Output hash files in standard formats (`.md5`, `.sha256`, `.sfv`, etc.)
- Supports many hash algorithms: MD2, MD4, MD5, SHA1, SHA256, SHA384, SHA512, SHA3 family, BLAKE2, Whirlpool, CRC32, & more (see below)
- Automatically detects available tools (OpenSSL, 7-Zip, etc.)
- User configuration for custom tool paths, output formatting, & more
- Shows compute time & file size
- Attribution: Script generated with the assistance of Grok & GitHub Copilot

## Requirements

- Windows 7 or newer
- Built-in `certutil` (all modern Windows)
- [7-Zip](https://www.7-zip.org/) for CRC32/SFV (optional)
- [OpenSSL](https://slproweb.com/products/Win32OpenSSL.html) for more hashes (optional)

## Installation

1. Download or clone this repository.
2. Place the scripts in `C:\tools\win-checksum-generator` (recommended).
3. (Optional) Run `install-context-menu.bat` as administrator to add a right-click menu entry.

## Usage

- **Drag-&-drop** one or more files onto `generate-checksums.bat`.
- **Right-click** any file & choose **Generate Checksum Files** (if installed).
- Customize algorithms, output directory, etc. via the top of the batch script.

## Supported Hash Algorithms

- MD2, MD4, MD5, SHA1, SHA256, SHA384, SHA512 (built-in)
- SHA3-224, SHA3-256, SHA3-384, SHA3-512 (with OpenSSL)
- BLAKE2b, BLAKE2s (with OpenSSL)
- RIPEMD160, Whirlpool, Tiger (with OpenSSL)
- CRC32 (with 7-Zip)

## Output

- Standard hash files: `filename.md5`, `filename.sha256`, etc.
- SFV/CRC: `filename.sfv`, `filename.crc32`
- Summary: `filename.checksums`
- Optionally: JSON or other formats (see config)

## Attribution

This script was generated with the assistance of Grok & GitHub Copilot.

## License

MIT License