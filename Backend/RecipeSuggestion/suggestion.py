import ast
import os
import re
from pathlib import Path

import pandas as pd

SCRIPT_DIR = Path(__file__).resolve().parent
DEFAULT_RECIPES_PATH = SCRIPT_DIR.parent / "data" / "RAW_recipes.csv"

# Expand user input so alternate names still match recipe text.
INGREDIENT_SYNONYMS: dict[str, list[str]] = {
    "bell pepper": ["bell pepper", "capsicum", "sweet pepper"],
    "capsicum": ["bell pepper", "capsicum", "sweet pepper"],
    "chilli pepper": ["chilli pepper", "chile pepper", "jalapeno", "jalepeno"],
    "jalepeno": ["jalapeno", "jalepeno", "chilli pepper"],
    "eggplant": ["eggplant", "aubergine"],
    "cilantro": ["cilantro", "coriander"],
    "corn": ["corn", "sweetcorn", "sweet corn"],
    "sweetcorn": ["corn", "sweetcorn", "sweet corn"],
    "radish": ["radish", "raddish"],
    "raddish": ["radish", "raddish"],
    "soy beans": ["soy beans", "soybean", "soy"],
    "sweetpotato": ["sweetpotato", "sweet potato"],
    "sweet potato": ["sweetpotato", "sweet potato"],
}

TOKEN_PATTERN = re.compile(r"[a-z]+")


def load_recipes(path: str | Path | None = None) -> pd.DataFrame:
    """Load RAW_recipes.csv and parse the ingredients column into a list."""
    if path is None:
        path = DEFAULT_RECIPES_PATH

    df = pd.read_csv(path)
    df["name"] = df["name"].str.replace(r"\s+", " ", regex=True).str.strip()
    df["description"] = df["description"].fillna("").str.strip()
    df["ingredients_list"] = df["ingredients"].apply(
        lambda x: [i.strip().strip("'\"") for i in ast.literal_eval(x)]
    )
    df["steps_list"] = df["steps"].apply(
        lambda x: [step.strip() for step in ast.literal_eval(x) if step.strip()]
    )
    return df


def parse_user_ingredients(user_input: str) -> list[str]:
    """Convert comma-separated user input into a normalized ingredient list."""
    return [i.strip().lower() for i in user_input.split(",") if i.strip()]


def _normalize(text: str) -> str:
    return text.strip().lower()


def _tokenize(text: str) -> set[str]:
    return set(TOKEN_PATTERN.findall(_normalize(text)))


def _expand_user_ingredient(user_ingredient: str) -> list[str]:
    normalized = _normalize(user_ingredient)
    aliases = INGREDIENT_SYNONYMS.get(normalized, [normalized])
    return list(dict.fromkeys(aliases))


def _ingredients_match(user_ingredient: str, recipe_ingredient: str) -> bool:
    user_aliases = _expand_user_ingredient(user_ingredient)
    recipe_normalized = _normalize(recipe_ingredient)
    recipe_tokens = _tokenize(recipe_ingredient)

    for alias in user_aliases:
        alias_normalized = _normalize(alias)
        if alias_normalized == recipe_normalized:
            return True

        alias_tokens = _tokenize(alias)
        if alias_tokens and alias_tokens.issubset(recipe_tokens):
            return True

        if len(alias_tokens) == 1:
            token = next(iter(alias_tokens))
            if len(token) >= 3 and token in recipe_tokens:
                return True

    return False


def match_score(user_ingredients: list[str], recipe_ingredients: list[str]) -> tuple[int, float, float]:
    """
    Score how well user ingredients match a recipe.

    Returns:
        matches: number of user ingredients found in the recipe
        coverage: share of recipe ingredients covered by the user list
        score: composite ranking score used for sorting
    """
    if not recipe_ingredients:
        return 0, 0.0, 0.0

    matched_recipe_indices: set[int] = set()
    user_matches = 0

    for user_ing in user_ingredients:
        for index, recipe_ing in enumerate(recipe_ingredients):
            if _ingredients_match(user_ing, recipe_ing):
                user_matches += 1
                matched_recipe_indices.add(index)
                break

    recipe_count = len(recipe_ingredients)
    user_count = len(user_ingredients)

    coverage = len(matched_recipe_indices) / recipe_count
    user_utilization = user_matches / user_count if user_count else 0.0
    missing_ratio = (recipe_count - len(matched_recipe_indices)) / recipe_count
    match_bonus = min(user_matches / 5, 1.0)

    score = (
        (0.45 * coverage)
        + (0.35 * user_utilization)
        + (0.20 * match_bonus)
        - (0.15 * missing_ratio)
    )

    return user_matches, coverage, score


def classify_recipe_ingredients(
    user_ingredients: list[str],
    recipe_ingredients: list[str],
) -> tuple[list[str], list[str]]:
    """Split recipe ingredients into matched and missing groups."""
    matched: list[str] = []
    missing: list[str] = []

    for recipe_ing in recipe_ingredients:
        if any(_ingredients_match(user_ing, recipe_ing) for user_ing in user_ingredients):
            matched.append(recipe_ing)
        else:
            missing.append(recipe_ing)

    return matched, missing


def recommend_recipes(
    df: pd.DataFrame,
    user_ingredients: list[str],
    top_n: int = 10,
    min_matches: int = 1,
) -> pd.DataFrame:
    """Rank recipes by composite match score."""
    scores = df["ingredients_list"].apply(
        lambda ingredients: match_score(user_ingredients, ingredients)
    )

    result = df.copy()
    result["matches"] = scores.apply(lambda item: item[0])
    result["coverage"] = scores.apply(lambda item: item[1])
    result["score"] = scores.apply(lambda item: item[2])

    ingredient_groups = result["ingredients_list"].apply(
        lambda ingredients: classify_recipe_ingredients(user_ingredients, ingredients)
    )
    result["matched_ingredients"] = ingredient_groups.apply(lambda item: item[0])
    result["missing_ingredients"] = ingredient_groups.apply(lambda item: item[1])

    filtered = result[result["matches"] >= min_matches].sort_values(
        by=["score", "coverage", "matches"],
        ascending=False,
    )

    return filtered[
        [
            "id",
            "name",
            "minutes",
            "description",
            "n_ingredients",
            "n_steps",
            "matches",
            "coverage",
            "score",
            "ingredients_list",
            "matched_ingredients",
            "missing_ingredients",
            "steps_list",
        ]
    ].head(top_n)


def recipe_suggestion() -> None:
    df = load_recipes()

    user_input = input("Which ingredients do you have? (comma-separated): ")
    user_ingredients = parse_user_ingredients(user_input)

    if not user_ingredients:
        print("No ingredients were provided.")
        return

    recommendations = recommend_recipes(df, user_ingredients)

    if recommendations.empty:
        print("No recipes matched those ingredients.")
        return

    print(f"\nTop {len(recommendations)} recommended recipes:\n")
    for _, row in recommendations.iterrows():
        pct = row["coverage"] * 100
        print(
            f"- {row['name']}  |  {row['matches']} matched ingredient(s)  |  {pct:.0f}% recipe coverage"
        )
