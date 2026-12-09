Given("the library and sports desk have found-item listings") do
  library = Facility.create!(name: "University Library", kind: "Library")
  sports = Facility.create!(name: "Sports Centre", kind: "Sports")
  @member = User.create!(email: "member@example.test", role: :member, password: "test-password")
  User.create!(email: "library@example.test", role: :staff, facility: library, password: "test-password")
  User.create!(email: "sports@example.test", role: :staff, facility: sports, password: "test-password")
  @umbrella = library.items.create!(name: "Navy umbrella", category: "Accessories", description: "Silver initials", found_date: Date.current)
  sports.items.create!(name: "Gym bag", category: "Bags", description: "Blue tape", found_date: Date.current)
end

Given("I sign in as {string}") do |email|
  visit login_path
  fill_in "Email", with: email
  fill_in "Password", with: "test-password"
  within("main") { click_button "Sign in" }
end

Given("the umbrella has a submitted claim") do
  @claim = @member.claims.build(item: @umbrella, evidence_description: "Demo proof", contact_details: "fictional@example.test")
  @claim.submit!
end

When("I search for {string}") do |query|
  visit root_path
  fill_in "Item name", with: query
  click_button "Search"
end

When("I claim the library umbrella") do
  visit listing_path(@umbrella)
  fill_in "Ownership evidence", with: "Demo proof"
  fill_in "Contact details", with: "fictional@example.test"
  click_button "Submit claim"
end

When("I open the staff claim") do
  visit staff_claim_path(@claim)
end

When("I attempt another claim directly") do
  page.driver.post listing_claims_path(@umbrella), claim: {
    evidence_description: "Duplicate proof", contact_details: "fictional@example.test"
  }
end

When("I attempt collection again directly") do
  page.driver.post collect_staff_claim_path(@claim)
end

When("I press {string}") do |button|
  click_button button
end

When("I add and edit a found item at my facility") do
  click_link "Add found item"
  fill_in "Public item name", with: "Pouch"
  select "Bags", from: "Category"
  fill_in "Private staff description", with: "Initials inside the lining"
  click_button "Save item"
  click_link "Edit item"
  fill_in "Public item name", with: "Canvas pouch"
  click_button "Save item"
end

Then("I see {string}") do |text|
  expect(page).to have_content(text)
end

Then("I do not see {string}") do |text|
  expect(page).to have_no_content(text)
end

Then("the response status is {int}") do |status|
  expect(page.status_code).to eq(status)
end

Then("the umbrella remains pending") do
  expect(@umbrella.reload).to be_claim_pending
  expect(@claim.reload).to be_submitted
end
