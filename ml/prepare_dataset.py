
from ucimlrepo import fetch_ucirepo
import pandas as pd

print("Downloading UCI Heart Disease dataset...")

# Fetch dataset
heart_disease = fetch_ucirepo(id=45)

X = heart_disease.data.features.copy()
y = heart_disease.data.targets.copy()

# Convert target into binary classification
y = y.iloc[:, 0]

dataset = X.copy()
dataset["target"] = (y > 0).astype(int)

# Save locally
dataset.to_csv("data/heart_disease.csv", index=False)

print("\nDataset saved successfully!")
print("File: data/heart_disease.csv")

print("\nFinal dataset shape:", dataset.shape)

print("\nTarget distribution:")
print(dataset["target"].value_counts())

print("\nMissing values:")
print(dataset.isnull().sum())

print("\nDataset preview:")
print(dataset.head())

print("\nFeature types:")
print(dataset.dtypes)
