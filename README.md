# WESAD Stress Classification in MATLAB

This project builds a MATLAB pipeline for the WESAD dataset:

1. convert WESAD subject `.pkl` files to MATLAB `.mat` files,
2. load chest physiological signals,
3. split the signal into time windows,
4. extract statistical features,
5. train and evaluate a stress classification model.

## Dataset Layout

Keep each WESAD subject in its original folder:

```text
S2/
  S2.pkl
  S2_quest.csv
  S2_respiban.txt
S3/
  S3.pkl
...
```

Large raw files and generated `.mat` files are ignored by Git.

## Requirements

- MATLAB
- Statistics and Machine Learning Toolbox, recommended for `fitcecoc`
- Python with `scipy`, only if you need to convert `.pkl` files to `.mat`

Install the Python dependency with:

```bash
pip install scipy
```

## Run

Open MATLAB in this folder and run:

```matlab
main
```

The pipeline writes outputs to:

```text
output/
  wesad_features.csv
  wesad_model.mat
```

## Labels Used

The default configuration keeps the three most useful WESAD states:

- `1`: baseline
- `2`: stress
- `3`: amusement

Labels outside this set are ignored.
