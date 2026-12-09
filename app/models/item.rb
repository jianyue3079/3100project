class Item < ApplicationRecord
  CATEGORIES = ["Accessories", "Bags", "Books & stationery", "Electronics", "Other"].freeze

  belongs_to :facility
  has_many :claims, dependent: :restrict_with_exception
  enum :status, { available: 0, claim_pending: 1, collected: 2 }, validate: true

  validates :name, presence: true, length: { maximum: 100 }
  validates :description, presence: true, length: { maximum: 1000 }
  validates :category, inclusion: { in: CATEGORIES }
  validates :found_date, presence: true
  validates :found_date, comparison: { less_than_or_equal_to: -> { Date.current } }, allow_nil: true

  def self.search(query:, facility_id:, category:)
    results = available.includes(:facility).order(found_date: :desc, id: :desc)
    if query.present?
      pattern = "%#{sanitize_sql_like(query.strip.downcase, "!")}%"
      results = results.where("LOWER(items.name) LIKE ? ESCAPE '!'", pattern)
    end
    results = results.where(facility_id: facility_id) if facility_id.present?
    results = results.where(category: category) if category.present?
    results
  end
end
