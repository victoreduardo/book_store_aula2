class TransfersController < ApplicationController
  before_action :require_login

  def new
    @transfer = Transfer.new
    @users    = User.where.not(id: current_user.id)
  end

  def create
    @transfer = Transfer.new(
      sender:       current_user,
      recipient_id: params.dig(:transfer, :recipient_id),
      amount:       params.dig(:transfer, :amount).to_i,
      note:         params.dig(:transfer, :note)
    )

    if @transfer.save
      redirect_to new_transfer_path,
        notice: "Transferência de #{@transfer.amount} créditos realizada!"
    else
      @users = User.where.not(id: current_user.id)
      render :new, status: :unprocessable_entity
    end
  end
end
