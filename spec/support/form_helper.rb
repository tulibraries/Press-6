# frozen_string_literal: true

require "spec_helper"

RSpec.shared_examples "email form" do
  before(:each) do
    ActionMailer::Base.deliveries = []
    allow(Flipflop).to receive(:cloudflare_turnstile?).and_return(false)
  end

  let(:the_email) { ActionMailer::Base.deliveries.first }
  let(:title) { I18n.t("tupress.forms.#{form_type}.title") }
  let(:params) do
    {
      form: {
        form_type:,
        name: "test",
        email: "test@example.com"
      }.merge(form_params || {})
    }
  end

  describe "" do
    it "renders the form" do
      get "/forms/#{form_type}"
      expect(response).to render_template(:new)
      expect(response.body).to include(title)
    end

    it "accepts information" do
      post(form_path(type: form_type), params:)
      expect(the_email.subject).to eq(title)
      expect(the_email.from).to eq([Mail::Address.new(ActionMailer::Base.default_params[:from]).address])
      expect(the_email.reply_to).to eq([params[:form][:email]])
      expect(the_email.cc).to eq([params[:form][:email]])
      expect(the_email.body.raw_source).to include(*form_params.values.flatten.compact_blank)
    end

    it "ignores unpermitted form fields" do
      params[:form][:unexpected_field] = "should not be included"

      post(form_path(type: form_type), params:)

      expect(response).to redirect_to(root_path)
      expect(the_email.body.raw_source).not_to include("should not be included")
    end

    it "fails on erroneous field options" do
      if form_type == "inquiries"
        params[:form][:add_to_mailing_list] = "1"
        params[:form][:remove_from_mailing_list] = "1"
        post(form_path(type: form_type), params:)
        expect(response.body).to match /Please check mailing options for errors/
      end
    end
  end
end
