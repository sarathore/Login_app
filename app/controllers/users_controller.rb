class UsersController < ApplicationController
  before_action :require_login, except: [:new, :create]

  def index
    if params[:user_id].present?
      @users = User.where(id: params[:user_id])
    else
      @users = User.all
    end
  end

  def new
    redirect_to home_path if logged_in?
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save 
      flash[:notice] = "Registration successful! Please log in."
      redirect_to new_session_path
    else
      render :new
    end
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user

    unless @user.authenticate(params[:user][:current_password])
      @user.errors.add(:current_password, "is incorrect")
      return render :edit
    end

    update_params = user_params.except(:current_password)
    
    update_params = update_params.except(:password) if update_params[:password].blank?

    if @user.update(update_params)
      flash[:notice] = "Profile updated successfully!"
      redirect_to home_path
    else
      render :edit
    end
  end

  def destroy
    @user = current_user
    if @user.destroy
      reset_session
      flash[:notice] = "Your account has been permanently deleted."
      redirect_to new_session_path
    else
      flash[:alert] = "Unable to delete your account."
      redirect_to home_path
    end
  end


  def show
    @user = User.find_by(id: params[:id])
    if @user
      render :show
    else
      flash[:error] = "User not found"
      redirect_to home_path
    end
  end

  def search
    if params[:user_id].present?
      @user = User.find_by(id: params[:user_id])
      if @user
        redirect_to user_path(@user)
      else
        flash[:error] = "User not found"
        redirect_to home_path
      end
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :current_password)
  end
end
