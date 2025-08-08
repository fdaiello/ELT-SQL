CREATE OR REPLACE PROCEDURE pixl.sp_visitors_labels_load(schema_name VARCHAR)
 LANGUAGE plpgsql
AS $$
BEGIN

    -- Choose schema
    EXECUTE 'SET search_path TO ' || schema_name;

    -- Create a temporary table with filtered records
    CREATE TEMP TABLE filtered_imports AS
    SELECT v.*
    FROM pixl.vw_imports_new v
    JOIN bocore.tenants t ON v.pixl_id = t.pixl_id
    WHERE t.schema = schema_name;

    -- Temp table with all marked labels for each user
    CREATE TEMP TABLE visitors_labels_tmp ( pixl_id BIGINT, email VARCHAR, label_id SMALLINT ) SORTKEY(email);

    INSERT INTO visitors_labels_tmp 
    SELECT pixl_id, email, 1 AS label_id FROM filtered_imports WHERE age_00_02_female != '' UNION ALL 
    SELECT pixl_id, email, 2 AS label_id FROM filtered_imports WHERE age_00_02_male != '' UNION ALL 
    SELECT pixl_id, email, 3 AS label_id FROM filtered_imports WHERE age_00_02_unknown_gender != '' UNION ALL 
    SELECT pixl_id, email, 4 AS label_id FROM filtered_imports WHERE age_03_05_female != '' UNION ALL 
    SELECT pixl_id, email, 5 AS label_id FROM filtered_imports WHERE age_03_05_male != '' UNION ALL 
    SELECT pixl_id, email, 6 AS label_id FROM filtered_imports WHERE age_03_05_unknown_gender != '' UNION ALL 
    SELECT pixl_id, email, 7 AS label_id FROM filtered_imports WHERE age_06_10_female != '' UNION ALL 
    SELECT pixl_id, email, 8 AS label_id FROM filtered_imports WHERE age_06_10_male != '' UNION ALL 
    SELECT pixl_id, email, 9 AS label_id FROM filtered_imports WHERE age_06_10_unknown_gender != '' UNION ALL 
    SELECT pixl_id, email, 10 AS label_id FROM filtered_imports WHERE age_11_15_female != '' UNION ALL 
    SELECT pixl_id, email, 11 AS label_id FROM filtered_imports WHERE age_11_15_male != '' UNION ALL 
    SELECT pixl_id, email, 12 AS label_id FROM filtered_imports WHERE age_11_15_unknown_gender != '' UNION ALL 
    SELECT pixl_id, email, 13 AS label_id FROM filtered_imports WHERE age_16_17_female != '' UNION ALL 
    SELECT pixl_id, email, 14 AS label_id FROM filtered_imports WHERE age_16_17_male != '' UNION ALL 
    SELECT pixl_id, email, 15 AS label_id FROM filtered_imports WHERE age_16_17_unknown_gender != '' UNION ALL 
    SELECT pixl_id, email, 16 AS label_id FROM filtered_imports WHERE ailment != '' UNION ALL 
    SELECT pixl_id, email, 17 AS label_id FROM filtered_imports WHERE alcohol_user != '' UNION ALL 
    SELECT pixl_id, email, 18 AS label_id FROM filtered_imports WHERE american_express_premium != '' UNION ALL 
    SELECT pixl_id, email, 19 AS label_id FROM filtered_imports WHERE american_express_regular != '' UNION ALL 
    SELECT pixl_id, email, 20 AS label_id FROM filtered_imports WHERE animal_welfare_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 21 AS label_id FROM filtered_imports WHERE any_donor != '' UNION ALL 
    SELECT pixl_id, email, 22 AS label_id FROM filtered_imports WHERE apparel_childrens != '' UNION ALL 
    SELECT pixl_id, email, 23 AS label_id FROM filtered_imports WHERE apparel_mens != '' UNION ALL 
    SELECT pixl_id, email, 24 AS label_id FROM filtered_imports WHERE apparel_mens_big_and_tall != '' UNION ALL 
    SELECT pixl_id, email, 25 AS label_id FROM filtered_imports WHERE apparel_womens != '' UNION ALL 
    SELECT pixl_id, email, 26 AS label_id FROM filtered_imports WHERE apparel_womens_petite != '' UNION ALL 
    SELECT pixl_id, email, 27 AS label_id FROM filtered_imports WHERE apparel_womens_plus_sizes != '' UNION ALL 
    SELECT pixl_id, email, 28 AS label_id FROM filtered_imports WHERE arts != '' UNION ALL 
    SELECT pixl_id, email, 29 AS label_id FROM filtered_imports WHERE arts_and_antiques_antiques != '' UNION ALL 
    SELECT pixl_id, email, 30 AS label_id FROM filtered_imports WHERE arts_and_antiques_art != '' UNION ALL 
    SELECT pixl_id, email, 31 AS label_id FROM filtered_imports WHERE arts_or_cultural_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 32 AS label_id FROM filtered_imports WHERE automotive_auto_parts_and_accessories != '' UNION ALL 
    SELECT pixl_id, email, 33 AS label_id FROM filtered_imports WHERE aviation != '' UNION ALL 
    SELECT pixl_id, email, 34 AS label_id FROM filtered_imports WHERE bank_card_holder != '' UNION ALL 
    SELECT pixl_id, email, 35 AS label_id FROM filtered_imports WHERE bank_card_presence_in_household != '' UNION ALL 
    SELECT pixl_id, email, 36 AS label_id FROM filtered_imports WHERE beauty_cosmetics != '' UNION ALL 
    SELECT pixl_id, email, 37 AS label_id FROM filtered_imports WHERE bizop != '' UNION ALL 
    SELECT pixl_id, email, 38 AS label_id FROM filtered_imports WHERE boating_sailing != '' UNION ALL 
    SELECT pixl_id, email, 39 AS label_id FROM filtered_imports WHERE books_and_magazines_magazines != '' UNION ALL 
    SELECT pixl_id, email, 40 AS label_id FROM filtered_imports WHERE books_and_music_books != '' UNION ALL 
    SELECT pixl_id, email, 41 AS label_id FROM filtered_imports WHERE books_and_music_books_audio != '' UNION ALL 
    SELECT pixl_id, email, 42 AS label_id FROM filtered_imports WHERE broader_living != '' UNION ALL 
    SELECT pixl_id, email, 43 AS label_id FROM filtered_imports WHERE camping_hiking != '' UNION ALL 
    SELECT pixl_id, email, 44 AS label_id FROM filtered_imports WHERE career_improvement != '' UNION ALL 
    SELECT pixl_id, email, 45 AS label_id FROM filtered_imports WHERE cat_owner != '' UNION ALL 
    SELECT pixl_id, email, 46 AS label_id FROM filtered_imports WHERE charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 47 AS label_id FROM filtered_imports WHERE childrens_apparel_infants_and_toddlers != '' UNION ALL 
    SELECT pixl_id, email, 48 AS label_id FROM filtered_imports WHERE childrens_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 49 AS label_id FROM filtered_imports WHERE childrens_interests != '' UNION ALL 
    SELECT pixl_id, email, 50 AS label_id FROM filtered_imports WHERE childrens_learning_and_activity_toys != '' UNION ALL 
    SELECT pixl_id, email, 51 AS label_id FROM filtered_imports WHERE childrens_products_general != '' UNION ALL 
    SELECT pixl_id, email, 52 AS label_id FROM filtered_imports WHERE childrens_products_general_baby_care != '' UNION ALL 
    SELECT pixl_id, email, 53 AS label_id FROM filtered_imports WHERE childrens_products_general_back_to_school != '' UNION ALL 
    SELECT pixl_id, email, 54 AS label_id FROM filtered_imports WHERE christian_families != '' UNION ALL 
    SELECT pixl_id, email, 55 AS label_id FROM filtered_imports WHERE collectibles_antiques != '' UNION ALL 
    SELECT pixl_id, email, 56 AS label_id FROM filtered_imports WHERE collectibles_arts != '' UNION ALL 
    SELECT pixl_id, email, 57 AS label_id FROM filtered_imports WHERE collectibles_coins != '' UNION ALL 
    SELECT pixl_id, email, 58 AS label_id FROM filtered_imports WHERE collectibles_general != '' UNION ALL 
    SELECT pixl_id, email, 59 AS label_id FROM filtered_imports WHERE collectibles_sports_memorabilia != '' UNION ALL 
    SELECT pixl_id, email, 60 AS label_id FROM filtered_imports WHERE collectibles_stamps != '' UNION ALL 
    SELECT pixl_id, email, 61 AS label_id FROM filtered_imports WHERE collector_avid != '' UNION ALL 
    SELECT pixl_id, email, 62 AS label_id FROM filtered_imports WHERE college_student != '' UNION ALL 
    SELECT pixl_id, email, 63 AS label_id FROM filtered_imports WHERE common_living != '' UNION ALL 
    SELECT pixl_id, email, 64 AS label_id FROM filtered_imports WHERE community_charities != '' UNION ALL 
    SELECT pixl_id, email, 65 AS label_id FROM filtered_imports WHERE comp_own != '' UNION ALL 
    SELECT pixl_id, email, 66 AS label_id FROM filtered_imports WHERE computers != '' UNION ALL 
    SELECT pixl_id, email, 67 AS label_id FROM filtered_imports WHERE computing_home_office_general != '' UNION ALL 
    SELECT pixl_id, email, 68 AS label_id FROM filtered_imports WHERE consumer_electronics != '' UNION ALL 
    SELECT pixl_id, email, 69 AS label_id FROM filtered_imports WHERE cooking_general != '' UNION ALL 
    SELECT pixl_id, email, 70 AS label_id FROM filtered_imports WHERE cooking_gourmet != '' UNION ALL 
    SELECT pixl_id, email, 71 AS label_id FROM filtered_imports WHERE crafts != '' UNION ALL 
    SELECT pixl_id, email, 72 AS label_id FROM filtered_imports WHERE credit_card_holder_unknown_type != '' UNION ALL 
    SELECT pixl_id, email, 73 AS label_id FROM filtered_imports WHERE credit_card_new_issue != '' UNION ALL 
    SELECT pixl_id, email, 74 AS label_id FROM filtered_imports WHERE credit_card_user != '' UNION ALL 
    SELECT pixl_id, email, 75 AS label_id FROM filtered_imports WHERE cultural_artistic_living != '' UNION ALL 
    SELECT pixl_id, email, 76 AS label_id FROM filtered_imports WHERE current_affairs_politics != '' UNION ALL 
    SELECT pixl_id, email, 77 AS label_id FROM filtered_imports WHERE debt_cons != '' UNION ALL 
    SELECT pixl_id, email, 78 AS label_id FROM filtered_imports WHERE dieting_weight_loss != '' UNION ALL 
    SELECT pixl_id, email, 79 AS label_id FROM filtered_imports WHERE discover_premium != '' UNION ALL 
    SELECT pixl_id, email, 80 AS label_id FROM filtered_imports WHERE discover_regular != '' UNION ALL 
    SELECT pixl_id, email, 81 AS label_id FROM filtered_imports WHERE diy_auto != '' UNION ALL 
    SELECT pixl_id, email, 82 AS label_id FROM filtered_imports WHERE diy_home != '' UNION ALL 
    SELECT pixl_id, email, 83 AS label_id FROM filtered_imports WHERE dog_owner != '' UNION ALL 
    SELECT pixl_id, email, 84 AS label_id FROM filtered_imports WHERE donation_contribution != '' UNION ALL 
    SELECT pixl_id, email, 85 AS label_id FROM filtered_imports WHERE dvds_videos != '' UNION ALL 
    SELECT pixl_id, email, 86 AS label_id FROM filtered_imports WHERE education_online != '' UNION ALL 
    SELECT pixl_id, email, 87 AS label_id FROM filtered_imports WHERE electronics_and_computing_tv_video_movie_watcher != '' UNION ALL 
    SELECT pixl_id, email, 88 AS label_id FROM filtered_imports WHERE electronics_computing_and_home_office != '' UNION ALL 
    SELECT pixl_id, email, 89 AS label_id FROM filtered_imports WHERE environment_or_wildlife_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 90 AS label_id FROM filtered_imports WHERE environmental_issues_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 91 AS label_id FROM filtered_imports WHERE equestrian != '' UNION ALL 
    SELECT pixl_id, email, 92 AS label_id FROM filtered_imports WHERE exercise_aerobic != '' UNION ALL 
    SELECT pixl_id, email, 93 AS label_id FROM filtered_imports WHERE exercise_running_jogging != '' UNION ALL 
    SELECT pixl_id, email, 94 AS label_id FROM filtered_imports WHERE exercise_walking != '' UNION ALL 
    SELECT pixl_id, email, 95 AS label_id FROM filtered_imports WHERE fishing != '' UNION ALL 
    SELECT pixl_id, email, 96 AS label_id FROM filtered_imports WHERE food_wines != '' UNION ALL 
    SELECT pixl_id, email, 97 AS label_id FROM filtered_imports WHERE foods_natural != '' UNION ALL 
    SELECT pixl_id, email, 98 AS label_id FROM filtered_imports WHERE gamblers != '' UNION ALL 
    SELECT pixl_id, email, 99 AS label_id FROM filtered_imports WHERE games_board_games_puzzles != '' UNION ALL 
    SELECT pixl_id, email, 100 AS label_id FROM filtered_imports WHERE games_computer_games != '' UNION ALL 
    SELECT pixl_id, email, 101 AS label_id FROM filtered_imports WHERE games_video_games != '' UNION ALL 
    SELECT pixl_id, email, 102 AS label_id FROM filtered_imports WHERE gaming != '' UNION ALL 
    SELECT pixl_id, email, 103 AS label_id FROM filtered_imports WHERE gaming_casino != '' UNION ALL 
    SELECT pixl_id, email, 104 AS label_id FROM filtered_imports WHERE gardening != '' UNION ALL 
    SELECT pixl_id, email, 105 AS label_id FROM filtered_imports WHERE gas_department_retail_card_holder != '' UNION ALL 
    SELECT pixl_id, email, 106 AS label_id FROM filtered_imports WHERE gasoline_or_retail_card_premium != '' UNION ALL 
    SELECT pixl_id, email, 107 AS label_id FROM filtered_imports WHERE gasoline_or_retail_card_regular != '' UNION ALL 
    SELECT pixl_id, email, 108 AS label_id FROM filtered_imports WHERE golf != '' UNION ALL 
    SELECT pixl_id, email, 109 AS label_id FROM filtered_imports WHERE grandchildren != '' UNION ALL 
    SELECT pixl_id, email, 110 AS label_id FROM filtered_imports WHERE health__charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 111 AS label_id FROM filtered_imports WHERE health_and_beauty != '' UNION ALL 
    SELECT pixl_id, email, 112 AS label_id FROM filtered_imports WHERE health_enthusiast != '' UNION ALL 
    SELECT pixl_id, email, 113 AS label_id FROM filtered_imports WHERE health_medical != '' UNION ALL 
    SELECT pixl_id, email, 114 AS label_id FROM filtered_imports WHERE high_end_appliances != '' UNION ALL 
    SELECT pixl_id, email, 115 AS label_id FROM filtered_imports WHERE high_tech_living != '' UNION ALL 
    SELECT pixl_id, email, 116 AS label_id FROM filtered_imports WHERE high_ticket_merchandise != '' UNION ALL 
    SELECT pixl_id, email, 117 AS label_id FROM filtered_imports WHERE highbrow != '' UNION ALL 
    SELECT pixl_id, email, 118 AS label_id FROM filtered_imports WHERE history_military != '' UNION ALL 
    SELECT pixl_id, email, 119 AS label_id FROM filtered_imports WHERE home_based_business != '' UNION ALL 
    SELECT pixl_id, email, 120 AS label_id FROM filtered_imports WHERE home_furnishings_decorating != '' UNION ALL 
    SELECT pixl_id, email, 121 AS label_id FROM filtered_imports WHERE home_living != '' UNION ALL 
    SELECT pixl_id, email, 122 AS label_id FROM filtered_imports WHERE house_plants != '' UNION ALL 
    SELECT pixl_id, email, 123 AS label_id FROM filtered_imports WHERE hunting != '' UNION ALL 
    SELECT pixl_id, email, 124 AS label_id FROM filtered_imports WHERE hunting_shooting != '' UNION ALL 
    SELECT pixl_id, email, 125 AS label_id FROM filtered_imports WHERE insurance_purchaser_flag != '' UNION ALL 
    SELECT pixl_id, email, 126 AS label_id FROM filtered_imports WHERE international_aid_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 127 AS label_id FROM filtered_imports WHERE investments_foreign != '' UNION ALL 
    SELECT pixl_id, email, 128 AS label_id FROM filtered_imports WHERE investments_personal != '' UNION ALL 
    SELECT pixl_id, email, 129 AS label_id FROM filtered_imports WHERE investments_real_estate != '' UNION ALL 
    SELECT pixl_id, email, 130 AS label_id FROM filtered_imports WHERE investments_stocks_bonds != '' UNION ALL 
    SELECT pixl_id, email, 131 AS label_id FROM filtered_imports WHERE investor != '' UNION ALL 
    SELECT pixl_id, email, 132 AS label_id FROM filtered_imports WHERE jewelry != '' UNION ALL 
    SELECT pixl_id, email, 133 AS label_id FROM filtered_imports WHERE knownsweepstakeschaser != '' UNION ALL 
    SELECT pixl_id, email, 134 AS label_id FROM filtered_imports WHERE lifestyles_interests_and_passions_collectibles != '' UNION ALL 
    SELECT pixl_id, email, 135 AS label_id FROM filtered_imports WHERE lifestyles_interests_and_passions_raft_hobbies != '' UNION ALL 
    SELECT pixl_id, email, 136 AS label_id FROM filtered_imports WHERE luggage != '' UNION ALL 
    SELECT pixl_id, email, 137 AS label_id FROM filtered_imports WHERE mag_subscriber != '' UNION ALL 
    SELECT pixl_id, email, 138 AS label_id FROM filtered_imports WHERE mail_order_donor != '' UNION ALL 
    SELECT pixl_id, email, 139 AS label_id FROM filtered_imports WHERE mastercard_premium != '' UNION ALL 
    SELECT pixl_id, email, 140 AS label_id FROM filtered_imports WHERE mastercard_regular != '' UNION ALL 
    SELECT pixl_id, email, 141 AS label_id FROM filtered_imports WHERE membership_clubs != '' UNION ALL 
    SELECT pixl_id, email, 142 AS label_id FROM filtered_imports WHERE military_memorabilia_weaponry != '' UNION ALL 
    SELECT pixl_id, email, 143 AS label_id FROM filtered_imports WHERE motorcycling != '' UNION ALL 
    SELECT pixl_id, email, 144 AS label_id FROM filtered_imports WHERE movie_collector != '' UNION ALL 
    SELECT pixl_id, email, 145 AS label_id FROM filtered_imports WHERE movie_ticket_purchaser != '' UNION ALL 
    SELECT pixl_id, email, 146 AS label_id FROM filtered_imports WHERE music_avid_listener != '' UNION ALL 
    SELECT pixl_id, email, 147 AS label_id FROM filtered_imports WHERE music_collector != '' UNION ALL 
    SELECT pixl_id, email, 148 AS label_id FROM filtered_imports WHERE music_home_stereo != '' UNION ALL 
    SELECT pixl_id, email, 149 AS label_id FROM filtered_imports WHERE music_player != '' UNION ALL 
    SELECT pixl_id, email, 150 AS label_id FROM filtered_imports WHERE musical_instruments != '' UNION ALL 
    SELECT pixl_id, email, 151 AS label_id FROM filtered_imports WHERE nascar != '' UNION ALL 
    SELECT pixl_id, email, 152 AS label_id FROM filtered_imports WHERE online_purchasing_indicator != '' UNION ALL 
    SELECT pixl_id, email, 153 AS label_id FROM filtered_imports WHERE online_ticket_purchaser != '' UNION ALL 
    SELECT pixl_id, email, 154 AS label_id FROM filtered_imports WHERE other_types_of_charitable_donations != '' UNION ALL 
    SELECT pixl_id, email, 155 AS label_id FROM filtered_imports WHERE outdoorsmen != '' UNION ALL 
    SELECT pixl_id, email, 156 AS label_id FROM filtered_imports WHERE paydayapp != '' UNION ALL 
    SELECT pixl_id, email, 157 AS label_id FROM filtered_imports WHERE pets != '' UNION ALL 
    SELECT pixl_id, email, 158 AS label_id FROM filtered_imports WHERE photography != '' UNION ALL 
    SELECT pixl_id, email, 159 AS label_id FROM filtered_imports WHERE photography_and_video_equipment != '' UNION ALL 
    SELECT pixl_id, email, 160 AS label_id FROM filtered_imports WHERE political_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 161 AS label_id FROM filtered_imports WHERE political_conservative_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 162 AS label_id FROM filtered_imports WHERE political_liberal_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 163 AS label_id FROM filtered_imports WHERE pool != '' UNION ALL 
    SELECT pixl_id, email, 164 AS label_id FROM filtered_imports WHERE premium_card_holder != '' UNION ALL 
    SELECT pixl_id, email, 165 AS label_id FROM filtered_imports WHERE presence_of_children != '' UNION ALL 
    SELECT pixl_id, email, 166 AS label_id FROM filtered_imports WHERE professional_living != '' UNION ALL 
    SELECT pixl_id, email, 167 AS label_id FROM filtered_imports WHERE reading_audio_books != '' UNION ALL 
    SELECT pixl_id, email, 168 AS label_id FROM filtered_imports WHERE reading_financial_newsletter_subscribers != '' UNION ALL 
    SELECT pixl_id, email, 169 AS label_id FROM filtered_imports WHERE reading_general != '' UNION ALL 
    SELECT pixl_id, email, 170 AS label_id FROM filtered_imports WHERE reading_magazines != '' UNION ALL 
    SELECT pixl_id, email, 171 AS label_id FROM filtered_imports WHERE reading_religious_inspirational != '' UNION ALL 
    SELECT pixl_id, email, 172 AS label_id FROM filtered_imports WHERE reading_science_fiction != '' UNION ALL 
    SELECT pixl_id, email, 173 AS label_id FROM filtered_imports WHERE religious_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 174 AS label_id FROM filtered_imports WHERE religious_inspirational != '' UNION ALL 
    SELECT pixl_id, email, 175 AS label_id FROM filtered_imports WHERE science_space != '' UNION ALL 
    SELECT pixl_id, email, 176 AS label_id FROM filtered_imports WHERE scuba_diving != '' UNION ALL 
    SELECT pixl_id, email, 177 AS label_id FROM filtered_imports WHERE self_improvement != '' UNION ALL 
    SELECT pixl_id, email, 178 AS label_id FROM filtered_imports WHERE sewing_knitting_needlework != '' UNION ALL 
    SELECT pixl_id, email, 179 AS label_id FROM filtered_imports WHERE single_parent != '' UNION ALL 
    SELECT pixl_id, email, 180 AS label_id FROM filtered_imports WHERE snow_skiing != '' UNION ALL 
    SELECT pixl_id, email, 181 AS label_id FROM filtered_imports WHERE spectator_sports_auto_motorcycle_racing != '' UNION ALL 
    SELECT pixl_id, email, 182 AS label_id FROM filtered_imports WHERE spectator_sports_baseball != '' UNION ALL 
    SELECT pixl_id, email, 183 AS label_id FROM filtered_imports WHERE spectator_sports_basketball != '' UNION ALL 
    SELECT pixl_id, email, 184 AS label_id FROM filtered_imports WHERE spectator_sports_football != '' UNION ALL 
    SELECT pixl_id, email, 185 AS label_id FROM filtered_imports WHERE spectator_sports_hockey != '' UNION ALL 
    SELECT pixl_id, email, 186 AS label_id FROM filtered_imports WHERE spectator_sports_soccer != '' UNION ALL 
    SELECT pixl_id, email, 187 AS label_id FROM filtered_imports WHERE spectator_sports_tv_sports != '' UNION ALL 
    SELECT pixl_id, email, 188 AS label_id FROM filtered_imports WHERE sports_and_leisure != '' UNION ALL 
    SELECT pixl_id, email, 189 AS label_id FROM filtered_imports WHERE sporty_living != '' UNION ALL 
    SELECT pixl_id, email, 190 AS label_id FROM filtered_imports WHERE tennis != '' UNION ALL 
    SELECT pixl_id, email, 191 AS label_id FROM filtered_imports WHERE theater_performing_arts != '' UNION ALL 
    SELECT pixl_id, email, 192 AS label_id FROM filtered_imports WHERE tobacco_user != '' UNION ALL 
    SELECT pixl_id, email, 193 AS label_id FROM filtered_imports WHERE travel != '' UNION ALL 
    SELECT pixl_id, email, 194 AS label_id FROM filtered_imports WHERE travel_and_entertainment_card_holder != '' UNION ALL 
    SELECT pixl_id, email, 195 AS label_id FROM filtered_imports WHERE travel_cruise_vacations != '' UNION ALL 
    SELECT pixl_id, email, 196 AS label_id FROM filtered_imports WHERE travel_domestic != '' UNION ALL 
    SELECT pixl_id, email, 197 AS label_id FROM filtered_imports WHERE travel_international != '' UNION ALL 
    SELECT pixl_id, email, 198 AS label_id FROM filtered_imports WHERE tv_cable != '' UNION ALL 
    SELECT pixl_id, email, 199 AS label_id FROM filtered_imports WHERE tv_satellite_dish != '' UNION ALL 
    SELECT pixl_id, email, 200 AS label_id FROM filtered_imports WHERE upscale_department_store_card_holder != '' UNION ALL 
    SELECT pixl_id, email, 201 AS label_id FROM filtered_imports WHERE upscale_living != '' UNION ALL 
    SELECT pixl_id, email, 202 AS label_id FROM filtered_imports WHERE value_priced_general_merchandise != '' UNION ALL 
    SELECT pixl_id, email, 203 AS label_id FROM filtered_imports WHERE vehicle_maintenance != '' UNION ALL 
    SELECT pixl_id, email, 204 AS label_id FROM filtered_imports WHERE veterans_charitable_donation != '' UNION ALL 
    SELECT pixl_id, email, 205 AS label_id FROM filtered_imports WHERE visa_gold_premium != '' UNION ALL 
    SELECT pixl_id, email, 206 AS label_id FROM filtered_imports WHERE visa_regular != '' UNION ALL 
    SELECT pixl_id, email, 207 AS label_id FROM filtered_imports WHERE vision_impaired != '' UNION ALL 
    SELECT pixl_id, email, 208 AS label_id FROM filtered_imports WHERE woodworking != '' UNION ALL 
    SELECT pixl_id, email, 209 AS label_id FROM filtered_imports WHERE young_mens_apparel != '';

    -- Insert new records into the target table
    INSERT INTO visitors_labels (email, label_id)
    SELECT  tmp.email, tmp.label_id
    FROM visitors_labels_tmp tmp
    LEFT JOIN visitors_labels vl
    ON tmp.email = vl.email
    AND tmp.label_id = vl.label_id
    WHERE vl.email IS NULL;

    -- Drop the temporary tables
    DROP TABLE visitors_labels_tmp;
    DROP TABLE filtered_imports;

END;
$$
