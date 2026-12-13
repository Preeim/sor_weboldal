require "test_helper"

class RecipeCommunityFlowTest < ActionDispatch::IntegrationTest
  test "create edit comment and delete recipe workflow" do
    user = users(:gabor)

    # 1. Belépés
    post login_path, params: { username: user.username, password: "titok" }
    assert_response :redirect
    follow_redirect!
    assert_equal user.id, session[:user]

    # 2. Új recept felvitele
    get new_recipe_path
    assert_response :success

    assert_difference("Recipe.count", 1) do
      post recipes_path, params: {
        recipe: {
          name: "Integrációs Teszt APA",
          style: "APA",
          batch_size: 20,
          og: "1.054",
          fg: "1.012",
          description: "Integrációs tesztben létrehozott recept."
        }
      }
    end
    assert_redirected_to recipes_path
    follow_redirect!
    assert_select "h3", /Integrációs Teszt APA/

    recipe = Recipe.find_by!(name: "Integrációs Teszt APA")

    # 3. Recept szerkesztése
    get edit_recipe_path(recipe)
    assert_response :success
    patch recipe_path(recipe), params: { recipe: { name: "Integrációs Teszt APA v2" } }
    assert_redirected_to recipes_path
    assert_equal "Integrációs Teszt APA v2", recipe.reload.name

    # 4. Komment és értékelés hozzáadása, majd törlése
    assert_difference("Comment.count", 1) do
      post add_recipe_comment_path, params: {
        comment: { recipe_id: recipe.id, rating: 5, text: "Remek recept!" }
      }
    end
    comment = recipe.comments.last
    assert_difference("Comment.count", -1) do
      delete comment_path(comment)
    end

    # 5. Recept törlése és kijelentkezés
    assert_difference("Recipe.count", -1) do
      delete recipe_path(recipe)
    end
    get logout_path
    assert_nil session[:user]
  end
end
