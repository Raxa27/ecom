class InvoicesController < ApplicationController
  before_action :authenticate_customer!

  def index
    @invoices = current_customer.invoices.order(created_at: :desc)
  end

  def show
    @invoice = current_customer.invoices.find(params[:id])
    @order = @invoice.order
  end

end