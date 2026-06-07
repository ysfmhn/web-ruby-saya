require 'sinatra'

# Fungsi untuk mengevaluasi ekspresi matematika dari inputan user
def hitung_f(fungsi_str, x)
  fungsi_aman = fungsi_str.downcase
                          .gsub('sin', 'Math.sin')
                          .gsub('cos', 'Math.cos')
                          .gsub('tan', 'Math.tan')
                          .gsub('exp', 'Math.exp')
                          .gsub('log', 'Math.log')
                          .gsub('sqrt', 'Math.sqrt')
                          .gsub('^', '**') 
  
  eval(fungsi_aman)
rescue => e
  raise "Penulisan fungsi tidak valid. Pastikan menggunakan format yang benar (contoh: x^2 + 2*x)"
end

get '/' do
  erb :index
end

post '/' do
  @fungsi = params[:fungsi]
  @a = params[:a].to_f
  @b = params[:b].to_f
  @h = params[:h].to_f

  begin
    if @h <= 0
      @error = "Nilai langkah (h) harus lebih besar dari 0."
    else
      # Menghitung nilai n = (b - a) / h
      n_kalkulasi = (@b - @a) / @h
      @n = n_kalkulasi.round

      # Validasi 1: Pastikan h membagi habis (b - a) sehingga n adalah bilangan bulat
      if (@n * @h).round(5) != (@b - @a).round(5)
        @error = "Gagal: Nilai h = #{@h} tidak pas membagi rentang dari #{@a} ke #{@b}. Jumlah upaselang (n) harus berupa bilangan bulat."
      
      # Validasi 2: Pastikan n bernilai genap (Syarat Mutlak Simpson 1/3)
      elsif @n <= 0 || @n.odd?
        @error = "Gagal: Berdasarkan h = #{@h}, didapat jumlah upaselang n = #{@n}. Untuk metode Simpson 1/3, nilai n wajib GENAP."
      
      else
        # Jika lolos validasi, hitung integralnya
        sum = hitung_f(@fungsi, @a) + hitung_f(@fungsi, @b)
        
        @tabel_iterasi = []
        @tabel_iterasi << { i: 0, x: @a, fx: hitung_f(@fungsi, @a), koef: 1 }

        (1..@n-1).each do |i|
          x_i = @a + (i * @h)
          fx_i = hitung_f(@fungsi, x_i)
          
          if i.odd?
            koef = 4
            sum += 4 * fx_i
          else
            koef = 2
            sum += 2 * fx_i
          end
          
          @tabel_iterasi << { i: i, x: x_i, fx: fx_i, koef: koef }
        end
        
        @tabel_iterasi << { i: @n, x: @b, fx: hitung_f(@fungsi, @b), koef: 1 }

        @hasil_akhir = (@h / 3.0) * sum
      end
    end
  rescue => e
    @error = e.message
  end

  erb :index
end

__END__
@@index
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kalkulator Integrasi Simpson 1/3</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; color: #333; margin: 0; padding: 20px; }
        .container { max-width: 800px; margin: 0 auto; background: #fff; padding: 30px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        h1 { text-align: center; color: #2c3e50; border-bottom: 2px solid #3498db; padding-bottom: 10px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; font-weight: bold; margin-bottom: 5px; color: #2c3e50; }
        input[type="text"], input[type="number"] { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px; box-sizing: border-box; font-size: 16px;}
        button { width: 100%; padding: 12px; background-color: #3498db; color: white; border: none; border-radius: 4px; font-size: 16px; font-weight: bold; cursor: pointer; transition: 0.3s; }
        button:hover { background-color: #2980b9; }
        .alert { padding: 15px; background-color: #e74c3c; color: white; border-radius: 4px; margin-bottom: 20px; }
        .result { margin-top: 30px; padding: 20px; background-color: #e8f8f5; border-left: 5px solid #1abc9c; border-radius: 4px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; background: white; }
        th, td { padding: 10px; border: 1px solid #bdc3c7; text-align: center; }
        th { background-color: #34495e; color: white; }
        .note { font-size: 0.85em; color: #7f8c8d; margin-top: 5px; }
    </style>
</head>
<body>

<div class="container">
    <h1>Kalkulator Simpson 1/3</h1>
    <p style="text-align: center; color: #7f8c8d;">Penyelesaian Integrasi Numerik Web-based</p>
    
    <% if @error %>
        <div class="alert"><%= @error %></div>
    <% end %>

    <form action="/" method="POST">
        <div class="form-group">
            <label for="fungsi">Fungsi f(x):</label>
            <input type="text" id="fungsi" name="fungsi" value="<%= @fungsi || 'x^2 + 2*x' %>" placeholder="Contoh: x^2 + 2*x" required>
            <div class="note">Gunakan <strong>x</strong> sebagai variabel. Untuk perkalian gunakan bintang (<strong>*</strong>), untuk pangkat gunakan topi (<strong>^</strong>).</div>
        </div>
        
        <div style="display: flex; gap: 15px;">
            <div class="form-group" style="flex: 1;">
                <label for="a">Batas Bawah (a):</label>
                <input type="number" step="any" id="a" name="a" value="<%= @a || 0 %>" required>
            </div>

            <div class="form-group" style="flex: 1;">
                <label for="b">Batas Atas (b):</label>
                <input type="number" step="any" id="b" name="b" value="<%= @b || 2 %>" required>
            </div>
        </div>

        <div class="form-group">
            <label for="h">Nilai Langkah (h):</label>
            <input type="number" step="any" id="h" name="h" value="<%= @h || 0.5 %>" required>
            <div class="note" style="color: #e74c3c;"><strong>PENTING:</strong> Pastikan nilai h menghasilkan Jumlah Upaselang (n) yang berangka <strong>Genap</strong>.</div>
        </div>

        <button type="submit">Hitung Integral</button>
    </form>

    <% if @hasil_akhir %>
        <div class="result">
            <h3>Hasil Perhitungan:</h3>
            <p><strong>Jumlah Upaselang (n) [genap]:</strong> <span style="color: #2980b9; font-weight: bold;"><%= @n %></span></p>
            <p><strong>Hasil Akhir Integral (I):</strong> <span style="font-size: 1.8em; color: #d35400;"><strong><%= @hasil_akhir.round(6) %></strong></span></p>
            
            <h4 style="margin-top: 30px;">Tabel Langkah Perhitungan (Iterasi):</h4>
            <table>
                <thead>
                    <tr>
                        <th>i</th>
                        <th>x_i</th>
                        <th>f(x_i)</th>
                        <th>Koefisien</th>
                        <th>Koef * f(x_i)</th>
                    </tr>
                </thead>
                <tbody>
                    <% @tabel_iterasi.each do |baris| %>
                        <tr>
                            <td><%= baris[:i] %></td>
                            <td><%= baris[:x].round(4) %></td>
                            <td><%= baris[:fx].round(5) %></td>
                            <td><%= baris[:koef] %></td>
                            <td><%= (baris[:koef] * baris[:fx]).round(5) %></td>
                        </tr>
                    <% end %>
                </tbody>
            </table>
        </div>
    <% end %>
</div>

</body>
</html>