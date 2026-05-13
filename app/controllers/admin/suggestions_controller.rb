class Admin::SuggestionsController < Admin::BaseController
  include Pagy::Backend

  def index
    @pagy, @suggestions = pagy(Suggestion.recent, limit: 20)
  end

  def show
    @suggestion = Suggestion.find(params[:id])
  end

  def update
    @suggestion = Suggestion.find(params[:id])
    if @suggestion.update(suggestion_params)
      redirect_to admin_suggestion_path(@suggestion), notice: "Status updated successfully."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def suggestion_params
    params.require(:suggestion).permit(:status)
  end
end
