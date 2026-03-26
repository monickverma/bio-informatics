%% Protein vs Calories vs Price — 3D Scatter Plot
% X = Protein content (g per 100g)
% Y = Cost per 30g protein (USD)
% Z = Calories per 100g
%
% Colors: Blue = Animal-Based, Red = Plant-Based
% Sphere size scales with protein density
%
% Requirements: MATLAB R2019b+ (uses scatter3 with SizeData)

clc; clear; close all;

%% ── DATA ─────────────────────────────────────────────────────────────────────
% Columns: protein(g/100g), calories(kcal/100g), cost($/30g protein), type(0=animal,1=plant)
% type: 0 = Animal-Based, 1 = Plant-Based

data = {
  % Name                   prot  cal    cost  type
  'Chicken Breast',         31,   165,   1.70,  0;
  'Canned Tuna',            26,   110,   1.10,  0;
  'Eggs',                   13,   155,   2.35,  0;
  'Egg Whites',             11,    52,   3.10,  0;
  'Turkey Breast',          29,   135,   3.10,  0;
  'Chicken Thigh',          26,   209,   2.45,  0;
  'Chicken Liver',          26,   167,   1.40,  0;
  'Ground Beef (Lean)',     26,   215,   3.55,  0;
  'Beef Mince',             21,   280,   2.90,  0;
  'Lamb Mince',             17,   280,   3.40,  0;
  'T-Bone Steak',           24,   271,   5.40,  0;
  'Rump Steak',             27,   215,   4.90,  0;
  'Beef Jerky',             33,   299,   4.70,  0;
  'Pork Medallion',         28,   185,   4.40,  0;
  'Kangaroo',               23,    98,   2.00,  0;
  'Canned Salmon',          25,   142,   3.10,  0;
  'Sardines',               25,   208,   2.80,  0;
  'Atlantic Salmon',        20,   208,   4.50,  0;
  'Salmon Fillet',          20,   208,   5.90,  0;
  'Barramundi',             19,    97,   5.60,  0;
  'Prawns (Frozen)',        22,    99,   4.50,  0;
  'Lamb Leg Steak',         25,   218,   4.80,  0;
  'Oyster Blade Steak',     23,   250,   4.05,  0;
  'Basa',                   20,    90,   3.10,  0;
  'Whey Isolate (WPI)',     90,   370,   2.50,  0;
  'Whey Conc. (WPC)',       80,   380,   2.20,  0;
  'Cottage Cheese',         11,    98,   3.05,  0;
  'Non-Fat Yoghurt',        10,    56,   2.50,  0;
  'Skim Milk',               3,    34,   1.30,  0;
  'Full Cream Milk',         3,    61,   1.60,  0;
  'Mozzarella',             22,   280,   2.10,  0;
  'Cheddar',                25,   402,   3.50,  0;
  'Parmesan (Dried)',       38,   431,   4.20,  0;
  % Plant-Based
  'TVP',                    52,   300,   1.00,  1;
  'Firm Tofu',              15,   144,   1.60,  1;
  'Tempeh',                 19,   195,   4.00,  1;
  'Seitan',                 25,   140,   3.50,  1;
  'Edamame',                11,   122,   3.10,  1;
  'Vegan Protein',          75,   380,   2.00,  1;
  'Hemp Protein',           50,   350,   2.60,  1;
  'Spirulina',              57,   290,   3.80,  1;
  'Soy Milk',                3,    54,   3.00,  1;
  'Soy Bean',               36,   446,   2.20,  1;
  'Soy Flour',              52,   366,   1.80,  1;
  'Nutritional Yeast',      45,   270,   2.60,  1;
  'Canned Lentils',          9,   116,   3.00,  1;
  'Red Lentil',             24,   340,   1.10,  1;
  'Canned Chickpeas',        9,   164,   1.55,  1;
  'Red Kidney Beans',        9,   127,   1.05,  1;
  'Canned Black Beans',      8,   132,   1.60,  1;
  'Kidney Bean',            22,   290,   1.20,  1;
  'Peanut Butter',          25,   588,   2.00,  1;
  'Peanut',                 24,   560,   1.50,  1;
  'Almond',                 21,   579,   3.40,  1;
  'Chia Seed',              17,   486,   3.20,  1;
  'Hemp Seed',              32,   553,   4.00,  1;
  'Pumpkin Seed',           30,   559,   3.80,  1;
  'Flaxseed',               18,   534,   1.80,  1;
  'Tahini',                 17,   595,   3.50,  1;
  'Oats',                   17,   389,   0.80,  1;
  'Oat Bran',               17,   246,   1.20,  1;
  'Quinoa',                 14,   368,   2.00,  1;
  'Brown Rice',              7,   370,   0.70,  1;
  'Wheat Germ',             23,   360,   2.20,  1;
};

% Parse columns
names  = data(:,1);
prot   = cell2mat(data(:,2));   % X
cal    = cell2mat(data(:,3));   % Z
cost   = cell2mat(data(:,4));   % Y
types  = cell2mat(data(:,5));   % 0=animal, 1=plant

n = length(names);

%% ── VALUE SCORE (0–100) ──────────────────────────────────────────────────────
prot_score  = min(prot/55, 1);
cal_score   = 1 - min(cal/700, 1);
price_score = 1 - min(cost/6, 1);
val_score   = round((prot_score*0.4 + cal_score*0.3 + price_score*0.3) * 100);

%% ── FIGURE SETUP ─────────────────────────────────────────────────────────────
fig = figure('Name','Protein × Calories × Price', ...
             'Color',[0.94 0.96 0.98], ...
             'Position',[80 80 1200 820]);

ax = axes('Parent',fig);
hold(ax,'on');
box(ax,'on');
grid(ax,'on');

% Light background grid style
set(ax, ...
    'Color',         [0.93 0.95 0.97], ...
    'GridColor',     [0.70 0.78 0.88], ...
    'GridAlpha',     0.7, ...
    'GridLineStyle', '-', ...
    'MinorGridColor',[0.80 0.87 0.93], ...
    'LineWidth',     0.8, ...
    'FontName',      'Helvetica', ...
    'FontSize',      10, ...
    'FontWeight',    'normal', ...
    'XColor',        [0.15 0.15 0.15], ...
    'YColor',        [0.15 0.15 0.15], ...
    'ZColor',        [0.15 0.15 0.15]);

%% ── SCATTER PLOTS ────────────────────────────────────────────────────────────
% Sphere size proportional to protein content
sz = (20 + prot * 2.8).^2 / 100;   % area in pts^2

% Color arrays
col_animal = [0.15 0.39 0.85];   % vivid blue
col_plant  = [0.86 0.15 0.15];   % vivid red

idx_animal = types == 0;
idx_plant  = types == 1;

% Animal scatter
h_animal = scatter3(ax, ...
    prot(idx_animal), cost(idx_animal), cal(idx_animal), ...
    sz(idx_animal), ...
    repmat(col_animal, sum(idx_animal), 1), ...
    'filled', 'MarkerFaceAlpha', 0.88, ...
    'MarkerEdgeColor', col_animal*0.6, ...
    'LineWidth', 0.5, ...
    'DisplayName', 'Animal-Based');

% Plant scatter
h_plant = scatter3(ax, ...
    prot(idx_plant), cost(idx_plant), cal(idx_plant), ...
    sz(idx_plant), ...
    repmat(col_plant, sum(idx_plant), 1), ...
    'filled', 'MarkerFaceAlpha', 0.88, ...
    'MarkerEdgeColor', col_plant*0.6, ...
    'LineWidth', 0.5, ...
    'DisplayName', 'Plant-Based');

%% ── DATA TIPS / LABELS ───────────────────────────────────────────────────────
% Add text labels — offset slightly from each point
% We label all points; use a smaller font and match dot color
label_offset_x = 1.5;
label_offset_y = 0.08;
label_offset_z = 12;

for i = 1:n
    if types(i) == 0
        tc = col_animal * 0.75;   % slightly darker for readability
    else
        tc = col_plant * 0.75;
    end
    text(ax, ...
        prot(i) + label_offset_x, ...
        cost(i) + label_offset_y, ...
        cal(i)  + label_offset_z, ...
        names{i}, ...
        'FontSize',   7.5, ...
        'FontName',   'Helvetica', ...
        'FontWeight', 'bold', ...
        'Color',      tc, ...
        'Interpreter','none');
end

%% ── AXIS LABELS & TITLE ──────────────────────────────────────────────────────
xlabel(ax, 'Protein Content (g per 100g)', ...
       'FontSize',14,'FontWeight','bold','Color',[0.75 0.15 0.15]);
ylabel(ax, 'Cost per 30g Protein (USD $)', ...
       'FontSize',14,'FontWeight','bold','Color',[0.72 0.42 0.04]);
zlabel(ax, 'Calories per 100g (kcal)', ...
       'FontSize',14,'FontWeight','bold','Color',[0.04 0.48 0.60]);

title(ax, {'PROTEIN  vs  CALORIES  vs  PRICE', ...
           '{\it3D comparison of financial and caloric cost of 30g protein}'}, ...
      'FontSize', 17, 'FontWeight', 'bold', 'Color', [0.08 0.08 0.18], ...
      'FontName', 'Helvetica');

%% ── AXIS TICKS ───────────────────────────────────────────────────────────────
set(ax, 'XTick', 0:10:90,   'XTickLabel', arrayfun(@(x) [num2str(x) 'g'],  0:10:90,  'UniformOutput',false));
set(ax, 'YTick', 0:1:6.5,   'YTickLabel', arrayfun(@(x) ['$' num2str(x)], 0:1:6.5,  'UniformOutput',false));
set(ax, 'ZTick', 0:100:700, 'ZTickLabel', arrayfun(@(x) [num2str(x) ' kcal'], 0:100:700, 'UniformOutput',false));

xlim(ax, [0 95]);
ylim(ax, [0 6.5]);
zlim(ax, [0 720]);

%% ── LEGEND ───────────────────────────────────────────────────────────────────
leg = legend(ax, [h_animal, h_plant], ...
             {'Animal-Based', 'Plant-Based'}, ...
             'Location',   'northeast', ...
             'FontSize',   12, ...
             'FontWeight', 'bold', ...
             'Box',        'on', ...
             'Color',      [1 1 1], ...
             'EdgeColor',  [0.78 0.85 0.93]);

%% ── INITIAL VIEW ANGLE ───────────────────────────────────────────────────────
view(ax, 35, 22);   % azimuth=35°, elevation=22° — matches original chart feel

%% ── COLORBAR for Value Score (optional) ─────────────────────────────────────
% Uncomment below to show a colorbar representing value score intensity
% Note: requires coloring by value score instead of fixed animal/plant colors
%
% all_colors = zeros(n, 3);
% for i = 1:n
%     frac = val_score(i)/100;
%     if types(i)==0
%         all_colors(i,:) = [0.15 0.39 0.85] * (0.5 + 0.5*frac);
%     else
%         all_colors(i,:) = [0.86 0.15 0.15] * (0.5 + 0.5*frac);
%     end
% end

%% ── ANNOTATIONS: highlight best value foods ─────────────────────────────────
[~, top5_idx] = sort(val_score, 'descend');
top5 = top5_idx(1:5);

for k = 1:length(top5)
    i = top5(k);
    if types(i)==0
        ac = col_animal;
    else
        ac = col_plant;
    end
    % Gold star annotation
    text(ax, prot(i)+2, cost(i)+0.15, cal(i)+30, ...
         ['★ ' names{i}], ...
         'FontSize',   8.5, ...
         'FontWeight', 'bold', ...
         'Color',      [0.85 0.55 0.0], ...
         'Interpreter','none');
end

%% ── INTERACTIVE ROTATE TIP ───────────────────────────────────────────────────
annotation('textbox', [0.01 0.01 0.35 0.04], ...
    'String',    'Tip: Click & drag to rotate · Scroll to zoom · Right-click drag to pan', ...
    'FontSize',  8.5, ...
    'Color',     [0.55 0.60 0.68], ...
    'EdgeColor', 'none', ...
    'BackgroundColor', 'none');

%% ── PRINT VALUE SCORES TO CONSOLE ───────────────────────────────────────────
fprintf('\n%-25s  %6s  %8s  %8s  %6s\n', 'Food', 'Prot.', 'Cal.', 'Cost', 'Score');
fprintf('%s\n', repmat('-', 1, 62));
[sorted_scores, si] = sort(val_score, 'descend');
for k = 1:n
    i = si(k);
    flag = '';
    if types(i)==0, flag='(A)'; else, flag='(P)'; end
    fprintf('%-25s  %5dg  %6d kcal  $%5.2f  %4d/100  %s\n', ...
        names{i}, prot(i), cal(i), cost(i), sorted_scores(k), flag);
end
fprintf('\n  (A) = Animal-Based   (P) = Plant-Based\n');
fprintf('  Score = weighted combo of protein density, low cal, low cost\n\n');