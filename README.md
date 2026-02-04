# Roket Aerodinamik Simülatörü (V7 Pro) 🚀

Bu proje, bir roketin geometrik ve çevresel verilerini kullanarak uçuş dinamiklerini, aerodinamik yüklerini ve stabilitesini analiz eden kapsamlı bir **MATLAB GUI** uygulamasıdır. Kullanıcıya hem görsel hem de sayısal analiz imkanı sunarak roket tasarım süreçlerini optimize etmeyi hedefler.



## 🛠️ Özellikler

* **Dinamik Girdi Paneli:** Gövde çapı, kütle, hız, hücum açısı ve irtifa gibi 10 farklı parametre üzerinde tam kontrol.
* **Akıllı Atmosfer Modeli:** Deniz seviyesinden 11.000 metreye kadar ISA (Uluslararası Standart Atmosfer) modelini kullanarak hava yoğunluğu ve ses hızı hesaplama.
* **Aerodinamik Hesaplamalar:**
    * **Normal Kuvvetler:** Gövde ($N_b$) ve kanat ($N_k$) bileşenlerinin ayrı ayrı analizi.
    * **Sürükleme (Drag):** Mach sayısına bağlı dalga sürüklemesi ve taban sürüklemesi modellemesi.
    * **Kuvvet ve Moment:** Kaldırma kuvveti, sürükleme kuvveti ve aerodinamik momentlerin hassas hesaplanması.
* **Stabilite Analizi:**
    * Basınç Merkezi (CP) ve Ağırlık Merkezi (CG) takibi.
    * **Statik Marj (SM):** Kalibre (cal) cinsinden stabilite durumu (Stabil, Kararsız, Aşırı Stabil).
* **Görselleştirme ve Raporlama:**
    * **Geometri Sekmesi:** Roketin 2D şeması üzerinde CP ve CG noktalarının anlık gösterimi.
    * **Grafik Sekmesi:** Hücum açısına göre $C_N$ ve Mach sayısına göre $C_D$/Stabilite değişim grafikleri.
    * **Formül Modülü:** Hesaplamalarda kullanılan fiziksel formüllerin ve ara değerlerin gösterildiği özel pencere.
    * **TXT Raporu:** Analiz sonuçlarını tarih damgasıyla dışa aktarma.

## 📈 Teknik Denklemler

Simülatör, aşağıdaki temel aerodinamik prensipleri temel alır:

* **Dinamik Basınç:** $q = \frac{1}{2} \rho V^2$
* **Statik Marj:** $SM = \frac{CP - CG}{D}$
* **Normal Kuvvet Katsayısı:** $C_N = (1.88 + \pi) \alpha$ (Basitleştirilmiş model)



## 🚀 Kurulum ve Çalıştırma

1.  Bilgisayarınızda **MATLAB**'ın yüklü olduğundan emin olun (R2018b+ önerilir).
2.  `roket_arayuzu.m` dosyasını indirin.
3.  MATLAB içerisinde dosyayı açın ve **Run** butonuna basın.
4.  Girdi değerlerini girdikten sonra **HESAPLA** butonuna tıklayarak analizi başlatın.

## 📋 Dosya İçeriği

* `roket_arayuzu.m`: Tüm arayüz kodlarını, atmosfer modelini ve aerodinamik çözümleyiciyi içeren ana fonksiyon dosyası.

## ⚠️ Önemli Not
Bu yazılım eğitim ve ön tasarım amaçlıdır. Kritik mühendislik görevleri için verilerin profesyonel CFD yazılımları veya rüzgar tüneli testleri ile doğrulanması önerilir.



<img width="1602" height="938" alt="image" src="https://github.com/user-attachments/assets/3ea379e3-a1c9-48e5-97de-be892c58b170" />


---
**Geliştirici:** [İsminiz]  
**Versiyon:** 7.0 (Pro)
