from pathlib import Path
import sys

project_root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(project_root))

from tools.convert_wesad_pickles import main


if __name__ == "__main__":
    main()
