import datetime
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from resources.lib import namedays  # noqa: E402

CALENDAR = namedays.load()


class NameDays(unittest.TestCase):
    def test_every_day_has_names(self):
        self.assertEqual(len(CALENDAR), 366)
        self.assertTrue(all(CALENDAR.values()))

    def test_known_days(self):
        self.assertIn('Jonas', namedays.names_on(CALENDAR, datetime.date(2027, 6, 24)))
        self.assertTrue(namedays.names_on(CALENDAR, datetime.date(2028, 2, 29)))

    def test_upcoming_crosses_new_year(self):
        days = [day for day, _ in namedays.upcoming(CALENDAR, datetime.date(2026, 12, 28))]
        self.assertEqual((len(days), days[-1]), (7, datetime.date(2027, 1, 3)))

    def test_month(self):
        self.assertEqual([len(namedays.month(CALENDAR, n)) for n in (1, 2, 4)], [31, 29, 30])

    def test_search_ignores_diacritics_and_case(self):
        self.assertEqual(namedays.search(CALENDAR, 'zivile'), namedays.search(CALENDAR, ' ŽIVILĖ '))
        self.assertEqual(namedays.search(CALENDAR, 'zivile')[0][0], 'Živilė')

    def test_exact_match_first(self):
        self.assertEqual(namedays.search(CALENDAR, 'jon')[0][0][:3], 'Jon')
        self.assertEqual(namedays.search(CALENDAR, 'jonas')[0][0], 'Jonas')

    def test_nothing_found(self):
        self.assertEqual(namedays.search(CALENDAR, 'xyz'), [])
        self.assertEqual(namedays.search(CALENDAR, '  '), [])


if __name__ == '__main__':
    unittest.main()
