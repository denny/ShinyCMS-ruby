# frozen_string_literal: true

# ShinyNewsletters plugin for ShinyCMS ~ https://shinycms.org
#
# Copyright 2009-2026 Denny de la Haye ~ https://denny.me
#
# ShinyCMS is free software; you can redistribute it and/or modify it under the terms of the GPL (version 2 or later)

require 'rails_helper'

# Tests for the newsletter edition mailer
RSpec.describe ShinyNewsletters::NewsletterMailer, type: :mailer do
  before do
    ShinyCMS::FeatureFlag.enable :send_emails
    ShinyCMS::FeatureFlag.enable :newsletters
  end

  after do
    ShinyCMS::FeatureFlag.disable :send_emails
    ShinyCMS::FeatureFlag.disable :newsletters
  end

  let( :edition ) { create :newsletter_edition }

  describe '.send_email' do
    context 'with a confirmed subscriber' do
      let( :subscriber ) { create :email_recipient, :confirmed, name: 'Test Subscriber' }

      it 'builds HTML and text email parts for the edition' do
        email = described_class.with( edition: edition, subscriber: subscriber ).send_email

        expect( email.to ).to eq [ subscriber.email ]
        expect( email.subject ).to eq edition.subject
        expect( email.html_part ).to be_present
        expect( email.text_part ).to be_present
        expect( email.perform_deliveries ).to be true
      end
    end

    context 'with an unconfirmed subscriber' do
      let( :subscriber ) { create :email_recipient }

      it 'builds the message but disables delivery' do
        email = described_class.with( edition: edition, subscriber: subscriber ).send_email

        expect( email.to ).to eq [ subscriber.email ]
        expect( email.perform_deliveries ).to be false
      end
    end
  end
end
