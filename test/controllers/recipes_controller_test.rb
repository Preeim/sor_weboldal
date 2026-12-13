require "test_helper"

class RecipesControllerTest < ActionDispatch::IntegrationTest
  test "should get recipes index and search" do
    get recipes_path
    assert_response :success
    assert_select ".recipe-card", Recipe.count

    get recipes_path, params: { query: "citrus" }
    assert_response :success
    assert_select ".recipe-card", 1
  end

  test "logged in user can create and delete own recipe" do
    user = users(:gabor)
    post login_path, params: { username: user.username, password: "titok" }

    assert_difference("Recipe.count", 1) do
      post recipes_path, params: {
        recipe: { name: "Új Teszt Lager", style: "Lager", batch_size: 20 }
      }
    end
    assert_redirected_to recipes_path

    created = Recipe.find_by!(name: "Új Teszt Lager")
    assert_difference("Recipe.count", -1) do
      delete recipe_path(created)
    end
    assert_redirected_to recipes_path
  end

  test "logged in user can add comment" do
    user = users(:gabor)
    post login_path, params: { username: user.username, password: "titok" }

    assert_difference("Comment.count", 1) do
      post add_recipe_comment_path, params: {
        comment: { recipe_id: recipes(:oatmeal_stout).id, rating: 5, text: "Nagyon finom!" }
      }
    end
    assert_redirected_to recipes_path
  end
end
