
from pathlib import Path

import joblib
import pandas as pd

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field


app = FastAPI(
    title="CardioGuard AI",
    description="Experimental cardiovascular data analysis API",
    version="2.0.0"
)

BASE_DIR = Path(__file__).resolve().parent
MODEL_PATH = BASE_DIR / "models" / "cardio_guard_combined.joblib"

if not MODEL_PATH.exists():
    raise FileNotFoundError(f"Model not found: {MODEL_PATH}")

artifact = joblib.load(MODEL_PATH)

model = artifact["pipeline"]
FEATURES = artifact["features"]

MODEL_NAME = artifact["test_metrics"]["name"]


class AssessmentInput(BaseModel):
    age: int = Field(ge=1, le=120)
    sex: int = Field(ge=0, le=1)
    cp: int = Field(ge=1, le=4)
    trestbps: float = Field(gt=0, le=300)
    chol: float = Field(ge=0, le=700)
    fbs: int = Field(ge=0, le=1)
    restecg: int = Field(ge=0, le=2)
    thalach: float = Field(gt=0, le=300)
    exang: int = Field(ge=0, le=1)
    oldpeak: float = Field(ge=0, le=15)
    slope: int = Field(ge=1, le=3)
    ca: float = Field(ge=0, le=3)
    thal: float = Field(ge=3, le=7)


@app.get("/")
def home():
    return {
        "message": "CardioGuard AI API is running",
        "model_loaded": True,
        "model_name": MODEL_NAME,
        "dataset_records": artifact["dataset_records"],
        "features_used": len(FEATURES)
    }


@app.post("/assess")
def assess(data: AssessmentInput):
    try:
        input_data = pd.DataFrame(
            [data.model_dump()]
        )

        # The new model uses only its selected 10 features.
        input_data = input_data[FEATURES]

        prediction = int(model.predict(input_data)[0])

        return {
            "prediction_class": prediction,
            "interpretation": (
                "Experimental model output: positive class."
                if prediction == 1
                else "Experimental model output: negative class."
            ),
            "model_name": MODEL_NAME,
            "disclaimer": (
                "Educational research prototype only. "
                "This output is not a medical diagnosis, "
                "does not establish or exclude disease, "
                "and must not guide medical decisions."
            )
        }

    except Exception as error:
        print("Assessment error:", str(error))

        raise HTTPException(
            status_code=500,
            detail="Model inference failed."
        ) from error
