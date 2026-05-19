class OrdersController < ApplicationController
  before_action :require_login

  def index
    @orders = current_user.orders.includes(:book)
  end

  def show
    @order = Order.find(params[:id])
  end
end
