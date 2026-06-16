class Admin::DashboardController < ApplicationController
  def index
    @total_products = Product.count
    @total_orders = Order.count
    @total_customers = Customer.count
    @recent_orders = Order.last(5)
  end
end