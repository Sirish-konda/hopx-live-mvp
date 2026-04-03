USE hopx_live_mvp;
INSERT INTO service_categories (name, icon)
VALUES ('Experts', 'psychology'),
    ('Teams', 'groups'),
    ('Trainers', 'school'),
    ('Skilled Trades', 'construction'),
    ('Events', 'event'),
    ('Food Providers', 'restaurant'),
    ('Transport', 'local_shipping'),
    ('B2B Staffing', 'business_center');
INSERT INTO providers (
        name,
        provider_type,
        category_id,
        subcategory,
        location,
        capacity,
        availability_status,
        rating
    )
VALUES (
        'Anna Business Consulting',
        'individual',
        1,
        'Business Consultant',
        'Berlin',
        2,
        'available',
        4.8
    ),
    (
        'Bright Event Crew',
        'team',
        2,
        'Event Crew',
        'Berlin',
        10,
        'available',
        4.6
    ),
    (
        'FitPro Trainers',
        'company',
        3,
        'Corporate Training',
        'Munich',
        20,
        'available',
        4.7
    ),
    (
        'FixWise Electricians',
        'team',
        4,
        'Electricians',
        'Hamburg',
        6,
        'limited',
        4.5
    ),
    (
        'Elite Waitstaff',
        'company',
        5,
        'Waiters',
        'Berlin',
        25,
        'available',
        4.9
    ),
    (
        'TasteHub Catering',
        'company',
        6,
        'Catering',
        'Frankfurt',
        150,
        'available',
        4.8
    ),
    (
        'QuickMove Vans',
        'company',
        7,
        'Delivery Vans with Drivers',
        'Berlin',
        8,
        'available',
        4.4
    ),
    (
        'WorkForce Now',
        'company',
        8,
        'Warehouse Staffing',
        'Berlin',
        40,
        'available',
        4.7
    ),
    (
        'ProRepair Solo',
        'individual',
        4,
        'General Technician',
        'Munich',
        1,
        'available',
        4.3
    ),
    (
        'ServeSmart Team',
        'team',
        5,
        'Hospitality Team',
        'Hamburg',
        12,
        'available',
        4.6
    ),
    (
        'Transit Crew Co',
        'team',
        7,
        'Logistics Team',
        'Frankfurt',
        5,
        'limited',
        4.2
    ),
    (
        'SkillBridge Staffing',
        'company',
        8,
        'Temporary Workers',
        'Remote',
        50,
        'available',
        4.5
    );