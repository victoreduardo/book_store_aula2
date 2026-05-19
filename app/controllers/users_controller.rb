class UsersController < ApplicationController
  before_action :require_login, only: [:profile, :update_profile]

  def new
    @user = User.new
  end

  def create
    @user = User.new(params[:user].permit!)

    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Conta criada! Bem-vindo, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def profile
    @user = current_user
  end

  def update_profile
    @user = current_user
    if @user.update(params[:user].permit(:name, :email))
      redirect_to profile_users_path, notice: "Perfil atualizado."
    else
      render :profile, status: :unprocessable_entity
    end
  end
end
