require "rails_helper"

RSpec.describe Claim do
  let(:library) { Facility.create!(name: "Library", kind: "Library") }
  let(:sports) { Facility.create!(name: "Sports", kind: "Sports centre") }
  let(:member) { User.create!(email: "member@example.test", password: "member-demo-123", role: :member) }
  let(:staff) { User.create!(email: "staff@example.test", password: "staff-demo-123", role: :staff, facility: library) }
  let(:outsider) { User.create!(email: "other@example.test", password: "other-demo-123", role: :staff, facility: sports) }
  let(:item) { library.items.create!(name: "Notebook", description: "Initials inside", category: "Books & stationery", found_date: Date.current) }
  let(:claim) { described_class.new(item: item, claimant: member, evidence_description: "Initials XY", contact_details: "fictional@example.test") }

  it "reserves an available item and records the claim" do
    claim.submit!
    expect(item.reload).to be_claim_pending
    expect(claim.reload).to be_submitted
  end

  it "changes no data when claim inputs are invalid" do
    claim.evidence_description = ""
    expect { claim.submit! }.to raise_error(ActiveRecord::RecordInvalid)
    expect(item.reload).to be_available
    expect(item.claims).to be_empty
  end

  it "blocks another submission while the item is reserved" do
    claim.submit!
    expect { claim.dup.submit! }.to raise_error(described_class::InvalidAction, /no longer available/)
    expect(item.claims.count).to eq(1)
  end

  it "rejects a staff account attempting to submit a claim" do
    claim.claimant = staff
    expect { claim.submit! }.to raise_error(described_class::InvalidAction, /Only members/)
    expect(item.reload).to be_available
  end

  it "allows only local staff to approve and collect, and blocks repeated collection" do
    claim.submit!
    expect { claim.review!(:approve, staff: outsider) }.to raise_error(described_class::InvalidAction, /this facility/)
    expect { claim.review!(:collect, staff: staff) }.to raise_error(described_class::InvalidAction, /current claim status/)
    expect(item.reload).to be_claim_pending
    claim.review!(:approve, staff: staff)
    claim.review!(:collect, staff: staff)
    expect(claim.reload).to be_collected
    expect(item.reload).to be_collected
    expect { claim.review!(:collect, staff: staff) }.to raise_error(described_class::InvalidAction)
  end

  it "does not reserve an item again when a previously rejected claim record is retried" do
    claim.submit!
    claim.review!(:reject, staff: staff)

    expect { claim.submit! }.to raise_error(described_class::InvalidAction, /already been submitted/)
    expect(item.reload).to be_available
    expect(claim.reload).to be_rejected
  end

  it "reopens a rejected listing for another member while blocking a duplicate from the same member" do
    claim.submit!
    claim.review!(:reject, staff: staff)
    expect(claim).to be_rejected
    expect(item.reload).to be_available

    expect { claim.dup.tap { |duplicate| duplicate.status = :submitted }.submit! }
      .to raise_error(described_class::InvalidAction, /already exists/)
    expect(item.reload).to be_available

    other_member = User.create!(email: "second@example.test", password: "member-demo-456", role: :member)
    second_claim = claim.dup
    second_claim.assign_attributes(claimant: other_member, status: :submitted)
    second_claim.submit!
    expect(item.reload).to be_claim_pending
  end
end
