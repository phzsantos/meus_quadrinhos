# frozen_string_literal: true

module Welcome
  module Dashboard
    class Organizer
      include Interactor::Organizer

      organize(
        DataSource,
        ComicsReadByYear,
        PagesReadByYear,
        ComicsReadByPublisher,
        ComicsReadByCharacter,
        ComicsReadByAuthor,
        ComicsReadByPaperType,
        ComicsReadByBookBinding,
        ComicsReadByPublicationType,
        ComicsReadByMonth,
        PagesReadByMonth,
        StoriesReadByMonth,
        ComicsReadByDayComparison,
        ReadingActivity,
        LatestReadings,
        GeneralStatistics,
        CollectionStatistics,
        ReadingRecords,
      )
    end
  end
end
