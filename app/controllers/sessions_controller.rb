class SessionsController < ApplicationController
  # Bejelentkezési oldal megjelenítése
  def login
    @sample_users = User.order(:id)
  end

  # Bejelentkezés feldolgozása (Pluto minta: User.authenticate + session[:user])
  def create
    @user = User.authenticate(params[:username], params[:password])
    if @user
      session[:user] = @user.id
      flash[:notice] = "Sikeres bejelentkezés! Üdvözlünk, #{@user.username}!"
      redirect_to root_path
    else
      flash[:alert] = "Hibás felhasználónév vagy jelszó!"
      redirect_back fallback_location: login_path
    end
  end

  # Kijelentkezés (session törlése)
  def destroy
    reset_session
    flash[:notice] = "Sikeresen kijelentkeztél."
    redirect_to login_path
  end
end
