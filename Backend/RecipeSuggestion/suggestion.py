import ast

import pandas as pd


def load_recipes(path="data/RAW_recipes.csv"):
    """Carrega o RAW_recipes.csv e converte a coluna 'ingredients' de string para lista."""
    df = pd.read_csv(path)
    df["name"] = df["name"].str.replace(r"\s+", " ", regex=True).str.strip()
    df["ingredients_list"] = df["ingredients"].apply(
        lambda x: [i.strip().strip("'\"") for i in ast.literal_eval(x)]
    )
    return df


def parse_user_ingredients(user_input):
    """Converte o input do utilizador (texto separado por vírgulas) numa lista limpa."""
    return [i.strip().lower() for i in user_input.split(",") if i.strip()]


def match_score(user_ingredients, recipe_ingredients):
    """
    Conta quantos ingredientes do utilizador aparecem na receita
    (correspondência parcial: 'chicken' encontra 'chicken broth').
    Devolve (num_matches, percentagem_da_receita_coberta).
    """
    recipe_ingredients_lower = [ri.lower() for ri in recipe_ingredients]
    user_ingredients_lower = [ui.lower() for ui in user_ingredients]

    matches = 0
    for user_ing in user_ingredients_lower:
        if any(user_ing in ri for ri in recipe_ingredients_lower):
            matches += 1

    if not recipe_ingredients_lower:
        return 0, 0.0

    coverage = matches / len(
        recipe_ingredients_lower
    )  # % da receita que o utilizador cobre
    return matches, coverage


def recommend_recipes(df, user_ingredients, top_n=10, min_matches=1):
    """Ordena as receitas por nº de ingredientes correspondentes e % de cobertura."""
    scores = df["ingredients_list"].apply(
        lambda ings: match_score(user_ingredients, ings)
    )
    df = df.copy()
    df["matches"] = scores.apply(lambda s: s[0])
    df["coverage"] = scores.apply(lambda s: s[1])

    result = df[df["matches"] >= min_matches].sort_values(
        by=["coverage", "matches"], ascending=False
    )
    return result[["id", "name", "matches", "coverage", "ingredients_list"]].head(top_n)


def recipe_suggestion():
    df = load_recipes()

    user_input = input("Que ingredientes tens disponíveis? (separados por vírgula): ")
    user_ingredients = parse_user_ingredients(user_input)

    if not user_ingredients:
        print("Não introduziste nenhum ingrediente.")
        return

    recommendations = recommend_recipes(df, user_ingredients)

    if recommendations.empty:
        print("Não encontrei nenhuma receita com esses ingredientes.")
        return

    print(f"\nTop {len(recommendations)} receitas recomendadas:\n")
    for _, row in recommendations.iterrows():
        pct = row["coverage"] * 100
        print(
            f"- {row['name']}  |  {row['matches']} ingrediente(s) tuas encontrados  |  {pct:.0f}% dos ingredientes da receita"
        )
