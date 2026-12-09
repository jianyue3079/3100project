require "rails_helper"

RSpec.describe Item do
  let(:facility) { Facility.create!(name: "Library", kind: "Library") }

  it "requires a found date and rejects future dates" do
    item = facility.items.build(name: "Umbrella", description: "Silver initials", category: "Accessories")
    expect(item).not_to be_valid
    expect(item.errors[:found_date]).to be_present
    item.found_date = Date.current + 1
    expect(item).not_to be_valid
    item.found_date = Date.current
    expect(item).to be_valid
  end

  it "applies filters and treats percent signs as literal search text" do
    other = Facility.create!(name: "Sports", kind: "Sports centre")
    jacket = facility.items.create!(name: "100% cotton Jacket", description: "Blue buttons", category: "Other", found_date: Date.current)
    other.items.create!(name: "100% cotton shirt", description: "Label inside", category: "Other", found_date: Date.current)
    facility.items.create!(name: "100% cotton scarf", description: "Blue stripes", category: "Accessories", found_date: Date.current)
    facility.items.create!(name: "Collected 100% cotton jacket", description: "Old record", category: "Other", status: :collected, found_date: Date.current)
    expect(described_class.search(query: "% COTTON ", facility_id: facility.id, category: "Other")).to eq([jacket])
    expect(described_class.search(query: "%%%%", facility_id: nil, category: nil)).to be_empty
  end
end
