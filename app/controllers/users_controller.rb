class UsersController < ApplicationController
  before_action :require_admin, only: [ :index ]
  before_action :find_user, only: [ :show, :edit, :update ]
  before_action :authorize_profile_access, only: [ :show, :edit, :update ]

  # Felhasználók listája (admin számára)
  def index
    @users = User.order(:id)
  end

  # Regisztrációs űrlap
  def new
    @user = User.new
  end

  # Új felhasználó regisztrálása
  def create
    @user = User.new(user_params)
    @user.role = :registered unless @session_user&.admin?

    if @user.save
      session[:user] = @user.id unless @session_user&.admin?
      flash[:notice] = "Sikeres regisztráció! Üdvözlünk, #{@user.username}!"
      redirect_to root_path
    else
      flash.now[:errors] = @user.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  # Felhasználói adatlap
  def show
  end

  # Profil szerkesztése űrlap
  def edit
  end

  # Profil adatainak mentése
  def update
    if @user.update(user_params)
      flash[:notice] = "A profil adatai sikeresen frissítve lettek!"
      redirect_to profile_path(@user)
    else
      flash.now[:errors] = @user.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  # Elfelejtett jelszó oldal
  def forgotten
    @user = User.new
  end

  # Elfelejtett jelszó kérés feldolgozása
  def recover
    email = params.dig(:user, :email)
    user = User.where(email: email).take
    if user
      flash[:notice] = "Jelszó-visszaállító üzenet elküldve a következő címre: #{user.email}."
    else
      flash[:alert] = "Nem található felhasználó ezzel az email címmel."
    end
    redirect_to login_path
  end

  private

  def user_params
    permitted = [ :username, :email, :shipping_address, :password, :password_confirmation ]
    permitted << :role if @session_user&.admin?
    params.require(:user).permit(permitted)
  end

  def find_user
    @user = User.find_by(id: params[:id])
  end

  def authorize_profile_access
    if @session_user.nil?
      flash[:alert] = "A profil megtekintéséhez bejelentkezés szükséges."
      redirect_to login_path
    elsif @user.nil? || (@user.id != @session_user.id && !@session_user.admin?)
      flash[:alert] = "Nincs jogosultságod ehhez a profilhoz."
      redirect_to root_path
    end
  end
end
