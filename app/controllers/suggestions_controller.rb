class SuggestionsController < ApplicationController
  def new
    @suggestion = Suggestion.new
  end

  def create
    @suggestion = Suggestion.new(suggestion_params)
    if @suggestion.save
      redirect_to complete_suggestions_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def complete
  end

  private

  def suggestion_params
    params.require(:suggestion).permit(:title, :body, :submitter_name, :submitter_contact)
  end
end
