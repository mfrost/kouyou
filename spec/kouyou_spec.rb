# frozen_string_literal: true

RSpec.describe Kouyou do
  it "has a version number" do
    expect(Kouyou::VERSION).not_to be_nil
  end

  describe Kouyou::ArgumentError do
    subject(:error) { described_class.new }

    it { is_expected.to be_a(Kouyou::Error) }
    it { is_expected.to be_a(ArgumentError) }
  end

  describe Kouyou::BuildError do
    subject(:error) { described_class.new }

    it { is_expected.to be_a(Kouyou::Error) }
  end
end
