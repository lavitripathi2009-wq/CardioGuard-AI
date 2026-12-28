
import pandas as pd
import numpy as np
import joblib

from pathlib import Path
from sklearn.model_selection import train_test_split
from sklearn.compose import ColumnTransformer
from sklearn.pipeline import Pipeline
from sklearn.impute import SimpleImputer
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, roc_auc_score, classification_report
)

BASE = Path(__file__).resolve().parent
DATA_DIR = BASE / "datasets" / "heart_disease_uci"
MODEL_DIR = BASE / "models"
MODEL_DIR.mkdir(exist_ok=True)

files = [
    "processed.cleveland.data",
    "processed.hungarian.data",
    "processed.switzerland.data",
    "processed.va.data"
]

columns = [
    "age", "sex", "cp", "trestbps", "chol",
    "fbs", "restecg", "thalach", "exang",
    "oldpeak", "slope", "ca", "thal", "target"
]

frames = []

for filename in files:
    df = pd.read_csv(
        DATA_DIR / filename,
        header=None,
        names=columns,
        na_values="?",
        skipinitialspace=True
    )
    df["source"] = filename
    frames.append(df)

data = pd.concat(frames, ignore_index=True)

features = [
    "age", "sex", "cp", "trestbps", "chol",
    "fbs", "restecg", "thalach", "exang", "oldpeak"
]

# Keep only records with a known target.
data = data.dropna(subset=["target"]).copy()

X = data[features]
y = (data["target"] > 0).astype(int)

categorical = ["sex", "cp", "fbs", "restecg", "exang"]
numerical = ["age", "trestbps", "chol", "thalach", "oldpeak"]

numeric_pipeline = Pipeline([
    ("imputer", SimpleImputer(strategy="median")),
    ("scaler", StandardScaler())
])

categorical_pipeline = Pipeline([
    ("imputer", SimpleImputer(strategy="most_frequent")),
    ("encoder", OneHotEncoder(handle_unknown="ignore"))
])

preprocessor = ColumnTransformer([
    ("numeric", numeric_pipeline, numerical),
    ("categorical", categorical_pipeline, categorical)
])

X_train, X_test, y_train, y_test = train_test_split(
    X, y,
    test_size=0.20,
    random_state=42,
    stratify=y
)

models = {
    "Logistic Regression": LogisticRegression(
        max_iter=2000,
        class_weight="balanced"
    ),
    "Random Forest": RandomForestClassifier(
        n_estimators=300,
        min_samples_leaf=2,
        class_weight="balanced",
        random_state=42
    )
}

results = []

print("\nCARDIOGUARD AI - COMBINED DATASET EXPERIMENT")
print("=" * 55)
print("Records:", len(data))
print("Features:", len(features))
print("Training records:", len(X_train))
print("Testing records:", len(X_test))
print("Target distribution:")
print(y.value_counts().sort_index())

for name, estimator in models.items():

    pipeline = Pipeline([
        ("preprocessor", preprocessor),
        ("model", estimator)
    ])

    pipeline.fit(X_train, y_train)

    predictions = pipeline.predict(X_test)
    probabilities = pipeline.predict_proba(X_test)[:, 1]

    metrics = {
        "name": name,
        "accuracy": accuracy_score(y_test, predictions),
        "precision": precision_score(
            y_test, predictions, zero_division=0
        ),
        "recall": recall_score(
            y_test, predictions, zero_division=0
        ),
        "f1": f1_score(
            y_test, predictions, zero_division=0
        ),
        "roc_auc": roc_auc_score(y_test, probabilities)
    }

    results.append((metrics, pipeline))

    print(f"\n{name}")
    print("-" * 40)

    for key, value in metrics.items():
        if key != "name":
            print(f"{key}: {value:.4f}")

    print("\nClassification report:")
    print(classification_report(
        y_test, predictions, zero_division=0
    ))

# Select using F1, with ROC-AUC as a tie-breaker.
results.sort(
    key=lambda item: (item[0]["f1"], item[0]["roc_auc"]),
    reverse=True
)

best_metrics, best_pipeline = results[0]

artifact = {
    "pipeline": best_pipeline,
    "features": features,
    "categorical_features": categorical,
    "numerical_features": numerical,
    "dataset_records": len(data),
    "dataset_sources": files,
    "target_definition": "0 versus greater than 0",
    "test_metrics": best_metrics,
    "random_state": 42
}

output_path = MODEL_DIR / "cardio_guard_combined.joblib"
joblib.dump(artifact, output_path)

print("\n" + "=" * 55)
print("SELECTED MODEL:", best_metrics["name"])
print("SAVED TO:", output_path)
print("EXPERIMENT COMPLETE")
