class RecipesController < ApplicationController
  before_action :require_login, only: [ :new, :create, :edit, :update, :destroy, :add_comment, :destroy_comment ]
  before_action :set_recipe, only: [ :edit, :update, :destroy ]
  before_action :authorize_recipe_owner, only: [ :edit, :update, :destroy ]

  # Recept Blog oldal - összes posztolt recept listázása és keresése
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

  # Új recept felvitele oldal
  def new
    @recipe = Recipe.new(
      style: "IPA",
      batch_size: 20,
      og: "1.055",
      fg: "1.012"
    )
  end

  # Új recept mentése az adatbázisba
  def create
    @recipe = @session_user.recipes.new(recipe_params)
    if @recipe.save
      redirect_to recipes_path, status: :see_other, notice: "A(z) '#{@recipe.name}' recept sikeresen közzétéve!"
    else
      flash.now[:alert] = @recipe.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  # Saját recept szerkesztése
  def edit
  end

  # Saját recept módosításainak mentése
  def update
    if @recipe.update(recipe_params)
      redirect_to recipes_path, status: :see_other, notice: "A(z) '#{@recipe.name}' recept sikeresen frissítve!"
    else
      flash.now[:alert] = @recipe.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  # Saját recept törlése
  def destroy
    name = @recipe.name
    @recipe.destroy!
    redirect_to recipes_path, status: :see_other, notice: "A(z) '#{name}' recept törölve lett."
  end

  # Komment és értékelés mentése az adatbázisba
  def add_comment
    recipe = Recipe.find_by(id: comment_params[:recipe_id])
    if recipe.nil?
      redirect_to recipes_path, status: :see_other, alert: "A kiválasztott recept nem található."
      return
    end

    comment = recipe.comments.new(
      user: @session_user,
      rating: comment_params[:rating],
      text: comment_params[:text]
    )

    if comment.save
      redirect_to recipes_path, status: :see_other, notice: "Értékelés és komment sikeresen rögzítve!"
    else
      redirect_to recipes_path, status: :see_other, alert: comment.errors.full_messages.to_sentence
    end
  end

  # Saját komment (vagy adminként bármely komment) törlése
  def destroy_comment
    comment = Comment.find_by(id: params[:id])
    if comment && (comment.user_id == @session_user.id || @session_user.admin?)
      comment.destroy!
      redirect_to recipes_path, status: :see_other, notice: "Komment törölve."
    else
      redirect_to recipes_path, status: :see_other, alert: "Nincs jogosultságod a komment törléséhez."
    end
  end

  private

  def set_recipe
    @recipe = Recipe.find_by(id: params[:id])
    if @recipe.nil?
      flash[:alert] = "A keresett recept nem található."
      redirect_to recipes_path
    end
  end

  def authorize_recipe_owner
    return if @recipe.nil?
    return if @recipe.user_id == @session_user.id || @session_user.admin?

    flash[:alert] = "Csak a saját receptjeidet szerkesztheted vagy törölheted!"
    redirect_to recipes_path
  end

  def recipe_params
    params.require(:recipe).permit(
      :name, :style, :batch_size, :og, :fg,
      :malts, :hops, :yeast, :additives,
      :mash_profile, :boil_time, :fermentation_temp, :description
    )
  end

  def comment_params
    params.require(:comment).permit(:recipe_id, :rating, :text)
  end
end
