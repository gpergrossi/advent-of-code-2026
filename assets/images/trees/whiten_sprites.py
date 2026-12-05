
from pathlib import Path
from PIL import Image

# Configuration
INPUT_FOLDER = Path("input")
OUTPUT_FOLDER = Path("output")


def convert_to_white(input_path: Path, output_path: Path) -> None:
    with Image.open(input_path) as image:
        # Preserve alpha, including fully transparent and partially transparent pixels.
        image = image.convert("RGBA")

        # Replace RGB with pure white while retaining original alpha.
        alpha = image.getchannel("A")
        white = Image.new("RGBA", image.size, (255, 255, 255, 255))
        white.putalpha(alpha)

        # PNG is lossless. Compression level 9 gives maximum compression.
        white.save(
            output_path,
            format="PNG",
            compress_level=9,
            optimize=True
        )


def main() -> None:
    OUTPUT_FOLDER.mkdir(parents=True, exist_ok=True)

    png_files = list(INPUT_FOLDER.glob("*.png"))

    if not png_files:
        print(f"No PNG files found in {INPUT_FOLDER.resolve()}")
        return

    for input_path in png_files:
        output_path = OUTPUT_FOLDER / input_path.name

        convert_to_white(input_path, output_path)
        print(f"Converted: {input_path.name}")

    print(f"\nFinished! Converted {len(png_files)} images.")


if __name__ == "__main__":
    main()
