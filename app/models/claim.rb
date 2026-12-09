class Claim < ApplicationRecord
  class InvalidAction < StandardError; end

  belongs_to :item
  belongs_to :claimant, class_name: "User", inverse_of: :claims

  enum :status, { submitted: 0, approved: 1, rejected: 2, collected: 3 }, validate: true
  validates :evidence_description, presence: true, length: { maximum: 1000 }
  validates :contact_details, presence: true, length: { maximum: 254 }
  validate :claimant_is_member

  def submit!
    raise InvalidAction, "This claim has already been submitted." unless new_record?
    raise InvalidAction, "Only members can make claims." unless claimant&.member?

    self.status = :submitted

    self.class.transaction(requires_new: true) do
      updated = Item.available.where(id: item_id).update_all(status: :claim_pending, updated_at: Time.current)
      raise InvalidAction, "This item is no longer available." unless updated == 1
      save!
    end
  rescue ActiveRecord::RecordNotUnique
    raise InvalidAction, "A claim already exists for this item."
  end

  def review!(action, staff:)
    unless staff&.staff? && staff.facility_id == item.facility_id
      raise InvalidAction, "Only staff from this facility can review the claim."
    end

    expected, next_claim, next_item = case action
    when :approve then [:submitted, :approved, :claim_pending]
    when :reject then [:submitted, :rejected, :available]
    when :collect then [:approved, :collected, :collected]
    else raise ArgumentError, "Unknown claim action: #{action}"
    end

    self.class.transaction(requires_new: true) do
      # Claim submissions and decisions acquire the item write lock first.
      updated = Item.claim_pending.where(id: item_id).update_all(status: next_item, updated_at: Time.current)
      raise InvalidAction, "This item has no active claim." unless updated == 1

      updated = self.class.where(id: id, status: expected).update_all(status: next_claim, updated_at: Time.current)
      raise InvalidAction, "This action is unavailable for the current claim status." unless updated == 1
    end
    reload
  end

  private

  def claimant_is_member
    errors.add(:claimant, "must be a member") unless claimant&.member?
  end
end
