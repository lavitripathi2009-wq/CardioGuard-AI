
import pandas as pd
from pathlib import Path

folder = Path("datasets/heart_disease_uci")

files = [
    "processed.cleveland.data",
    "processed.hungarian.data",
    "processed.switzerland.data",
    "processed.va.data",
]

columns = [
    "age", "sex", "cp", "trestbps", "chol",
    "fbs", "restecg", "thalach", "exang",
    "oldpeak", "slope", "ca", "thal", "target"
]

frames = []

for filename in files:
    path = folder / filename

    df = pd.read_csv(
        path,
        header=None,
        names=columns,
        na_values="?",
        skipinitialspace=True
    )

    print(f"\n{filename}")
    print("Records:", len(df))
    print("Missing values:", df.isna().sum().sum())
    print("Target distribution:")
    print(df["target"].value_counts(dropna=False).sort_index())

    df["source"] = filename
    frames.append(df)

combined = pd.concat(frames, ignore_index=True)

print("\n========== COMBINED DATASET ==========")
print("Shape:", combined.shape)
print("Records per hospital:")
print(combined["source"].value_counts())
print("\nMissing values:")
print(combined.isna().sum())
print("\nTarget distribution:")
print(combined["target"].value_counts(dropna=False).sort_index())
