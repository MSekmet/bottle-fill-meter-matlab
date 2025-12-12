% Görüntüyü Yükleyin ve Gri Tonlamaya Çevirin
img = imread('sc9.jpg'); % Şişe görüntüsü
gray_img = rgb2gray(img); % Gri tonlamaya çevir
figure, imshow(gray_img); title('Gri Tonlama');

% Median Filtre Uygulama (Gürültü Azaltma)
gray_img = medfilt2(gray_img, [11 11]); % Median filtre
figure, imshow(gray_img); title('Median Filtrelenmiş Görüntü');

% 2. Bottom-Hat Filtreleme (Koyu Nesneleri Vurgulama)
se = strel('disk', 200); % Disk şeklinde yapısal eleman
bottom_hat = imbothat(gray_img, se); % Bottom-Hat işlemi
figure, imshow(bottom_hat); title('Bottom-Hat Filtreleme Sonucu');

% Piksel Değerlerini Kümeleme (K-means)
pixel_values = double(bottom_hat(:)); % Piksel değerlerini sütun vektörü haline getir
k = 2; % İki küme: şişe ve arka plan
[idx, centers] = kmeans(pixel_values, k); % K-means kümeleme

% Koyu Küme Maskesi Oluşturma
[~, dark_cluster] = min(centers); % Koyu nesne kümesini seç
binary_mask = reshape(idx == dark_cluster, size(gray_img)); % Maskeyi yeniden şekillendir
binary_mask = ~binary_mask; % Maskeyi ters çevir
figure, imshow(binary_mask); title('K-means ile Binary Görüntü');

% Küçük Alanları Kaldırma ve Doldurma
min_area = 2400; % Kaldırılacak minimum alan (piksel sayısı)
binary_mask = bwareaopen(binary_mask, min_area); % Küçük alanları temizle

% Morfolojik İşlemlerle Maske Düzeltme
se = strel('disk', 5); % Küçük bir disk yapısal eleman
binary_mask = imclose(binary_mask, se); % Boşlukları kapatma
binary_mask = imfill(binary_mask, 'holes'); % Şişe içindeki boşlukları doldurma
figure, imshow(binary_mask); title('Düzeltilmiş Binary Görüntü');

% Nesneleri Tespit Etme (Kapak ve Sıvı)
stats = regionprops(binary_mask, 'BoundingBox', 'Centroid', 'Area');

% Eğer yalnızca 1 nesne varsa (sadece kapak):
if length(stats) < 2
    disp('Şişe boş! Doluluk oranı: 0%');
    figure, imshow(img); % Görüntüyü göster
    title(sprintf('Şişenin doluluk oranı: 0%')); % Başlıkta doluluk oranını yaz
    return;
end

% Kapak (en üstteki nesne) ve sıvıyı (ikinci nesne) belirleme
% BoundingBox'un Y koordinatını al
y_coordinates = arrayfun(@(s) s.BoundingBox(2), stats);

% Y koordinatına göre sırala (küçükten büyüğe)
[~, idx_sorted] = sort(y_coordinates, 'ascend');

% En üstteki nesne (kapak) ve ikinci nesne (sıvı) belirlenir
cap = stats(idx_sorted(1)); % Kapak (en üstteki nesne)
liquid = stats(idx_sorted(2)); % Sıvı (ikinci nesne)

% Şişe Yüksekliğini Hesaplama (Kapak tabanı ve sıvı tabanı arasındaki mesafe)
bottle_top = cap.BoundingBox(2) + cap.BoundingBox(4); % Kapak altı
bottle_bottom = liquid.BoundingBox(2) + liquid.BoundingBox(4); % Sıvı altı
bottle_height = bottle_bottom - bottle_top;

% Sıvı Yüksekliğini Hesaplama
liquid_height = liquid.BoundingBox(4);

% Doluluk Oranı Hesaplama
fill_ratio = liquid_height / bottle_height * 100; % Yüzdelik olarak ifade
fprintf('Şişenin doluluk oranı: %.2f%%\n', fill_ratio);
figure, imshow(img); % Görüntüyü göster
title(sprintf('Şişenin doluluk oranı: %.2f%%', fill_ratio)); % Başlıkta doluluk oranını yaz
