Most factory definitions live in the Spotlight gem (See `Spotlight::Engine.root.join("spec","factories")`).

To use a factory, call `FactoryBot.create` or `FactoryBot.build`. For example, to create a superadmin user, call `FactoryBot.create(:site_admin)`.