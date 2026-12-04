This directory is where we modify Spotlight factories with custom behaviours. We place customizations here instead of in `spec/factories` to avoid loading conflicts/errors with the Spotlight gem.

The files in this dir are loaded in `rails_helper.rb` on line 78:

```ruby
  # Adds our custom factories
  Dir[Rails.root.join('spec', 'modified_factories', '**', '*.rb')].sort.each { |file| require file }
```

To create a new modified factory, call `FactoryBot.modify` with the factory name:

```ruby
FactoryBot.modify do
  factory :featured_image, class: 'Spotlight::FeaturedImage' do
    # custom code here
  end
end
```