class RecipesController < ApplicationController
  # Recept Blog oldal - összes posztolt recept listázása adatbázisból
  def index
    @recipes = Recipe.includes(:user, comments: :user).order(created_at: :desc)
    if params[:query].present?
      q = "%#{params[:query].downcase}%"
      @recipes = @recipes.where(
        "LOWER(name) LIKE :q OR LOWER(style) LIKE :q OR LOWER(description) LIKE :q",
        q: q
      )
    end
    @comment = Comment.new
  end

  # Recept Post oldal - új recept modell példány inicializálása a formhoz
  def new
    @recipe = Recipe.new(
      style: "IPA",
      batch_size: 20,
      og: "1.055",
      fg: "1.012"
    )
  end

  def create
    recipe_name = params.dig(:recipe, :name).presence || "Új házi sör recept"
    redirect_to recipes_path, status: :see_other, notice: "A(z) '#{recipe_name}' recept űrlapja beküldve"
  end

  def add_comment
    redirect_to recipes_path, status: :see_other, notice: "Komment űrlap beküldve."
  end
end
