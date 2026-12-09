# These lowercase .test addresses and credentials are fictional public demo accounts.
library = Facility.find_or_create_by!(name: "University Library") { |f| f.kind = "Library" }
sports = Facility.find_or_create_by!(name: "University Sports Centre") { |f| f.kind = "Sports centre" }

[
  ["member@example.test", :member, nil],
  ["library@example.test", :staff, library],
  ["sports@example.test", :staff, sports]
].each do |email, role, facility|
  User.find_or_create_by!(email: email) do |user|
    user.role = role
    user.facility = facility
    user.password = "CampusDemo2026!"
  end
end

[
  [library, "Navy umbrella", "Accessories", "Small silver initials inside the strap.", 1],
  [library, "Green notebook", "Books & stationery", "Inside cover has a hand-drawn bird.", 2],
  [library, "USB-C charger", "Electronics", "White 30W brick with a blue cable tie.", 3],
  [sports, "Black gym bag", "Bags", "Contains synthetic sample equipment labels.", 1],
  [sports, "Blue water bottle", "Accessories", "Two stars scratched into the base.", 2],
  [sports, "Badminton racket cover", "Other", "Red zip pull on one side.", 4]
].each do |facility, name, category, description, days_ago|
  facility.items.find_or_create_by!(name: name) do |item|
    item.category = category
    item.description = description
    item.found_date = Date.current - days_ago
  end
end
