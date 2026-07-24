# CulinarySync

CulinarySync is a mobile-first culinary assistant that helps users decide what to cook with the ingredients they already have. The system combines a recipe recommendation engine with a computer vision pipeline for ingredient identification, delivered through a native iOS client backed by a Python API.

The project is split into two main components: a **FastAPI backend** that handles recipe matching, image classification, and optional image enrichment, and a **SwiftUI iOS app** that provides the user interface for searching recipes, scanning ingredients, and viewing full recipe details.

---

## Screenshots

| Home | Scan | Recipe detail |
|:--:|:--:|:--:|
| <img src="docs/screenshots/home.png" alt="Home screen with ingredient search and recipe results" width="240" /> | <img src="docs/screenshots/scan.png" alt="Scan screen identifying a banana from a photo" width="240" /> | <img src="docs/screenshots/recipe-detail.png" alt="Recipe detail with ingredients and step-by-step instructions" width="240" /> |
| Search by ingredients and browse ranked recipes | Identify ingredients from camera or gallery | View description, matched ingredients, and instructions |

---

## Features

### Recipe Recommendations
Enter a comma-separated list of ingredients and receive ranked recipe suggestions. Results are ranked using a composite score based on ingredient coverage, user input utilization, and missing-ingredient penalties. Recipe cards show match statistics, ingredient previews, and optional cover images fetched from Unsplash.

Tap any recipe card to open a detail screen with the full description, preparation time, step-by-step instructions, and a breakdown of ingredients you already have versus those you still need.

### Ingredient Identification
Capture or upload a photo of a fruit or vegetable and receive the top three predicted ingredient labels with confidence scores. Select a prediction, add it to your ingredient list, or jump directly to recipe search. The classifier supports 36 ingredient categories, including apple, tomato, onion, garlic, potato, and others.

### Scan-to-Search Workflow
The Scan and Home tabs share a common ingredient list. Ingredients identified from photos can be added incrementally and used to trigger a recipe search without retyping.

### Label Correction (Data Collection)
When the model misclassifies an ingredient, corrected images can be submitted through the API. These samples are stored locally for future model retraining.

### Localization
The iOS app supports English and Portuguese, adapting automatically to the device language.

---

## Architecture

```
┌─────────────────────┐         HTTP/JSON          ┌──────────────────────────┐
│   iOS App (SwiftUI) │  ◄──────────────────────►  │   Backend (FastAPI)      │
│                     │                            │                          │
│  • Home (recipes)   │                            │  • Recipe engine         │
│  • Scan (camera)    │                            │  • Ingredient classifier │
│  • Recipe detail    │                            │  • Image service         │
└─────────────────────┘                            └────────────┬─────────────┘
         │                                                       │
         │  IngredientStore (shared state)                       │
         │  APIService (network layer)                           │
         │                                                       │
         └───────────────────────────────────────┌───────────────▼─────────────┐
                                                 │  PyTorch (MobileNetV2)      │
                                                 │  Recipe dataset (CSV)       │
                                                 │  Training images            │
                                                 └─────────────────────────────┘
```

### Backend

| Component | Technology | Purpose |
|-----------|------------|---------|
| API server | FastAPI, Uvicorn | REST endpoints and request handling |
| Recipe engine | pandas | Ingredient matching against a recipe dataset |
| Classifier | PyTorch, torchvision | MobileNetV2 fine-tuned for 36 ingredient classes |
| Image service | httpx, Unsplash API | Optional recipe cover images |

### Mobile App

| Component | Technology | Purpose |
|-----------|------------|---------|
| UI framework | SwiftUI | Tab-based navigation and custom theme |
| Networking | `APIService` (URLSession) | Centralized JSON and multipart API requests |
| State | `IngredientStore` | Shared ingredient list across Home and Scan tabs |
| Camera | UIImagePickerController | Photo capture and library selection |
| Localization | `Localizable.strings` | English and Portuguese UI strings |

---

## Project Structure

```
CulinarySync/
├── docs/
│   └── screenshots/                   # App screenshots for documentation
│       ├── home.png
│       ├── scan.png
│       └── recipe-detail.png
├── Backend/
│   ├── main.py                        # FastAPI application entry point
│   ├── requirements.txt               # Python dependencies
│   ├── data/                          # Dataset (not tracked in git)
│   │   ├── RAW_recipes.csv            # Recipe dataset
│   │   ├── images/                    # Training/validation/test splits
│   │   └── user_correction/           # User-submitted label corrections
│   └── RecipeSuggestion/
│       ├── suggestion.py              # Recipe loading, matching, and ranking
│       ├── inference.py               # Ingredient classification inference
│       ├── model.py                   # MobileNetV2 model definition
│       ├── dataset.py                 # DataLoader setup for training
│       ├── train.py                   # Model training script
│       ├── image_service.py           # Unsplash image lookup
│       ├── class_names.txt            # Supported ingredient labels
│       └── best_ingredient_model.pt   # Trained weights (not tracked in git)
└── MobileApp/
    └── MobileApp/
        ├── MobileAppApp.swift         # App entry point
        ├── ContentView.swift          # Tab navigation
        ├── HomeView.swift             # Recipe search and results list
        ├── IngredientScanView.swift   # Camera and identification screen
        ├── RecipeDetailView.swift     # Full recipe detail screen
        ├── RecipeCardView.swift       # Recipe result card component
        ├── Recipe.swift               # Recipe data model
        ├── IngredientPrediction.swift # Classification response model
        ├── IngredientStore.swift      # Shared ingredient state
        ├── APIService.swift           # Backend API client
        ├── Theme.swift                # App color palette
        ├── UIImagePickerController.swift
        ├── en.lproj/Localizable.strings
        ├── pt.lproj/Localizable.strings
        └── APIConfig.swift.example    # Backend URL configuration template
```

---

## Prerequisites

### Backend
- Python 3.11 or later
- macOS with Apple Silicon (MPS acceleration) or a CUDA-capable GPU (optional but recommended for training)

### Mobile App
- macOS with Xcode 15 or later
- iOS 17+ device or simulator
- A physical device is required to test the camera feature

### External Services (Optional)
- [Unsplash API](https://unsplash.com/developers) access key for recipe cover images

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/CulinarySync.git
cd CulinarySync
```

### 2. Set up the backend

Create and activate a virtual environment:

```bash
cd Backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

Place the required data files in `Backend/data/`:

- `RAW_recipes.csv` — recipe dataset with `ingredients`, `steps`, `description`, and `minutes` columns (Food.com format supported)
- `images/train/`, `images/validation/`, `images/test/` — image folders organized by ingredient class (required only for training)

Place the trained model weights at:

```
Backend/RecipeSuggestion/best_ingredient_model.pt
```

Start the API server:

```bash
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

The interactive API documentation is available at `http://localhost:8000/docs`.

#### Optional: Unsplash integration

```bash
export UNSPLASH_ACCESS_KEY="your_access_key_here"
```

Without this key, recipe recommendations still work; cover images will simply be omitted.

### 3. Configure the iOS app

Copy the configuration template and set your machine's local IP address:

```bash
cp MobileApp/MobileApp/APIConfig.swift.example MobileApp/MobileApp/APIConfig.swift
```

Edit `APIConfig.swift`:

```swift
enum APIConfig {
    static let baseURL = "http://192.168.x.x:8000"
}
```

Use your computer's LAN IP so the iOS device or simulator can reach the backend. Both devices must be on the same network.

Open `MobileApp/MobileApp.xcodeproj` in Xcode, select a target device, and run the app.

---

## App Workflow

1. **Search by ingredients** — On the Home tab, enter ingredients manually or manage them via removable chips, then tap **Find recipes**.
2. **Browse results** — Review ranked recipe cards with coverage and match statistics.
3. **View recipe details** — Tap a card to see the description, preparation time, full ingredient breakdown, and numbered instructions.
4. **Scan ingredients** — On the Scan tab, photograph an ingredient and review the top three predictions.
5. **Add and search** — Add a detected ingredient to the shared list or tap **Find recipes** to jump back to Home and search automatically.

---

## API Reference

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/health` | Health check |
| `POST` | `/recommend` | Return ranked recipe suggestions for a list of ingredients |
| `POST` | `/identify-ingredient` | Classify an ingredient from an uploaded image |
| `GET` | `/known-ingredients` | List all supported ingredient labels |
| `POST` | `/label-correction` | Submit a corrected image for a known ingredient label |

### Example: Recipe recommendation

```bash
curl -X POST http://localhost:8000/recommend \
  -H "Content-Type: application/json" \
  -d '{"ingredients": ["onion", "garlic", "tomato"], "top_n": 5}'
```

#### `/recommend` response fields

| Field | Type | Description |
|-------|------|-------------|
| `id` | integer | Recipe identifier |
| `name` | string | Recipe name |
| `minutes` | integer | Estimated preparation time |
| `description` | string | Recipe description |
| `n_ingredients` | integer | Total number of ingredients |
| `n_steps` | integer | Number of preparation steps |
| `matches` | integer | User ingredients found in the recipe |
| `coverage` | float | Share of recipe ingredients covered (0–1) |
| `score` | float | Composite ranking score |
| `ingredients_list` | string[] | Full ingredient list |
| `matched_ingredients` | string[] | Ingredients the user already has |
| `missing_ingredients` | string[] | Ingredients the user still needs |
| `steps_list` | string[] | Step-by-step instructions |
| `image_url` | string \| null | Optional Unsplash cover image URL |

### Example: Ingredient identification

```bash
curl -X POST http://localhost:8000/identify-ingredient \
  -F "file=@photo.jpg"
```

---

## Training the Classifier

The ingredient classifier is a MobileNetV2 model fine-tuned on a custom image dataset. Training images should be organized in class subfolders under `Backend/data/images/`.

```bash
cd Backend/RecipeSuggestion
python train.py
```

The script trains for 25 epochs, saves the best checkpoint to `best_ingredient_model.pt`, and writes the class list to `class_names.txt`. Inference can be tested independently:

```bash
python inference.py path/to/image.jpg
```

---

## Supported Ingredients

The classifier recognizes 36 categories:

apple, banana, beetroot, bell pepper, cabbage, capsicum, carrot, cauliflower, chilli pepper, corn, cucumber, eggplant, garlic, ginger, grapes, jalepeno, kiwi, lemon, lettuce, mango, onion, orange, paprika, pear, peas, pineapple, pomegranate, potato, raddish, soy beans, spinach, sweetcorn, sweetpotato, tomato, turnip, watermelon

---

## Recipe Matching Algorithm

Recommendations are computed by comparing the user's ingredient list against each recipe in the dataset:

1. **Word-level matching** — a user ingredient matches a recipe ingredient when it appears as a whole word or token, reducing false positives (e.g., `pea` no longer matches `pear`).
2. **Synonym expansion** — common aliases are treated as equivalent (e.g., `capsicum` and `bell pepper`, `corn` and `sweetcorn`).
3. **Match count** — total number of user ingredients found in the recipe.
4. **Coverage** — ratio of matched recipe ingredients to the total ingredients in the recipe.
5. **Composite score** — weighted combination of coverage, user ingredient utilization, match bonus, and a penalty for missing ingredients.
6. **Ranking** — recipes are sorted by composite score, then coverage, then match count.
7. **Detail enrichment** — each result includes matched and missing ingredient lists plus full preparation steps for the detail screen.

---

## Configuration Notes

The following files are excluded from version control and must be configured locally:

| File | Purpose |
|------|---------|
| `Backend/data/` | Recipe CSV, training images, and user corrections (~3 GB) |
| `Backend/RecipeSuggestion/*.pt` | Trained model weights (~9 MB) |
| `MobileApp/MobileApp/APIConfig.swift` | Backend URL for the iOS client |

---

## License

This project is provided as-is for educational and personal use. Third-party datasets and API services (Unsplash, Food.com recipe data) are subject to their respective terms of use.
