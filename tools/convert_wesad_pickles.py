import argparse
import pickle
from pathlib import Path

import scipy.io as sio


def convert_subject(subject_dir: Path, overwrite: bool = False) -> bool:
    subject = subject_dir.name
    pkl_path = subject_dir / f"{subject}.pkl"
    mat_path = subject_dir / f"{subject}.mat"

    if not pkl_path.exists():
        return False

    if mat_path.exists() and not overwrite:
        print(f"Skip existing: {mat_path}")
        return True

    print(f"Converting: {pkl_path}")
    with pkl_path.open("rb") as handle:
        data = pickle.load(handle, encoding="latin1")

    sio.savemat(mat_path, {"data": data}, do_compression=True)
    return True


def main() -> None:
    parser = argparse.ArgumentParser(description="Convert WESAD .pkl files to MATLAB .mat files.")
    parser.add_argument("--base", default=".", help="Folder containing S2, S3, ... subject folders.")
    parser.add_argument("--overwrite", action="store_true", help="Overwrite existing .mat files.")
    args = parser.parse_args()

    base = Path(args.base).resolve()
    converted = 0

    for subject_dir in sorted(base.glob("S*")):
        if subject_dir.is_dir() and convert_subject(subject_dir, args.overwrite):
            converted += 1

    print(f"Finished. Subjects processed: {converted}")


if __name__ == "__main__":
    main()
