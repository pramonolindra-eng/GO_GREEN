<?php

namespace App\Support;

use Carbon\CarbonInterface;

class DateLabel
{
    private const MONTHS = [
        1 => 'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
    ];

    public static function format(?CarbonInterface $date): string
    {
        if ($date === null) {
            return '';
        }

        return sprintf(
            '%02d %s %d',
            $date->day,
            self::MONTHS[$date->month],
            $date->year,
        );
    }
}
