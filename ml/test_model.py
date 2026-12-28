import joblib
import pandas as pd

model = joblib.load("models/cardio_guard_model.joblib")

# Take one existing dataset record for a technical smoke test
data = pd.read_csv("data/heart_disease.csv")
sample = data.drop(columns=["target"]).iloc[[0]]

result = model.predict(sample)

print("Model loaded successfully!")
print("Input shape:", sample.shape)
print("Model output:", result[0])