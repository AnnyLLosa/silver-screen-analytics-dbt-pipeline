# Silver_Screen Analytics - Project

📊 Project Overview

This data analytics project processes and analyzes data from a film distribution company to provide insights into financial performance, film profitability, and operational efficiency by location.

The sources:  Information about movies released in 2024 and rented out by “Silver Screen”.
- movie_catalogue
  
  Column Name          Description                                       Example
  movie_id             Unique identifier for each movie,                 2024_PIX_001_100
                       often composed of a combination of studio,
                       year, and a unique code.

  movie_title          The title of the movie.                           Inside Out 2

  release_date         The official release date of the movie in         
                       YYYY-MM-DD format.                                2024-06-14

  genre                The genre of the movie, describing the type 
                       of content.                                       Animation

  country              The country where the movie was produced.         USA

  studio               The production studio responsible for             Pixar
                       making the movie.                                 

  budget               The production budget of the movie,               $200,000,000
                       typically in dollars.                             

  director             The director of the movie.                        Pete Docter

  rating               The movie’s age rating, describing the            PG
                       appropriate audience (e.g., PG, R).              

  minutes              The runtime of the movie in minutes.              100


- invoices:  The invoices issued for showing a specific movie at various theater locations during different months

  Column Name          Description                                        Example
  movie_id             A unique identifier for each movie,                2024_PIX_001_100
                       typically consisting of the studio,
                       year, and a unique movie code.                     

  invoice_id           A unique identifier for each invoice issued        2024-06-01_NJ_001_851
                       for a specific movie at a specific location
                       during a particular month.                         

  month                The month in which the invoice was issued,         2024-06-01
                       in the format YYYY-MM-DD.                          

  location_id          The identifier of the movie theater location,      NJ_001
                       which is where the movie was shown.                

  Studio               The production studio responsible for the movie,   Pixar
                       such as Pixar, Marvel Studios, etc.                

  Release Date         The official release date of the movie,            2024-06-14
                       when it was first available to the public
                       in theaters.                                       

  Weekly price         The weekly price charged for showing               100000
                       the movie at the specific location.               

  Total_invoice_sum    The total sum of the invoice for the week,         400000
                       typically calculated as the weekly price
                       multiplied by the number of weeks or total shows.  


- nj_001  Information on all transactions
  
  Column Name          Description                                        Example
  timestamp            The date and time the transaction occurred,        2024-05-07
                       formatted as YYYY-MM-DD.                           

  transaction_id       A unique alphanumeric identifier assigned          8INcKAEyOcGrV8dw6dBk
                       to each transaction. This ensures each
                       transaction is uniquely identified.                
 
  movie_id             A unique identifier for the movie being viewed     2024_20C_014_130
                       in the transaction, usually tied to the movie's
                       ID.                                                

  ticket_amount        The number of tickets purchased in this            4
                       particular transaction.                            

  price                The price per ticket for the transaction.          8
                       This is the cost of a single ticket.               

  transaction_         The total amount of money spent in the             32
  total                transaction, calculated as ticket_amount
                       * price.                                           

  is_discounted        A boolean value indicating whether the             TRUE
                       transaction involved a discounted ticket.
                       TRUE for discounted, FALSE for full price.         

  is_3D                A boolean value indicating whether the movie       FALSE
                       shown was in 3D. TRUE if the movie was in 3D,
                       FALSE if not.

- nj_002:  Daily sales information

  Column Name          Description                                        Example
  date                 The date of the ticket sales transaction,          2024-05-01
                       formatted as YYYY-MM-DD. This represents
                       the day for which ticket sales are recorded.       

   movie_id            A unique identifier for the movie being sold,      2024_20C_014_130
                       typically tied to a movie's ID.                    

   ticket_amount     The number of tickets sold on the given day.       141

   ticket_price      The price per ticket sold on that particular day.  18

   total_earned      The total revenue earned from ticket sales on      2538
                     the specified date, calculated as ticket_amount
                     * ticket_price.                                    


- nj_003:  tracks individual purchases, covering various product types such as tickets, snacks, and drinks.  

  Column Name         Description                                        Example
  timestamp           The date and time when the transaction occurred,   2024-05-01
                      formatted as YYYY-MM-DD.                           

  transaction_id      A unique alphanumeric identifier assigned to       D4H59JEWT2D7DSIHVET7
                      each transaction, ensuring that each transaction
                      can be uniquely identified.                        

   product_type       The type of product involved in the transaction,   drinks
                      which could be a ticket, drink, snack, etc.        

   details            For tickets, this indicates the movie being        2024_20C_014_130 (for tickets)
                      viewed, represented by the movie_id. For other
                      products, it remains empty or unspecified.         

   amount             The quantity of the product purchased in           2
                      the transaction.                                   

   price              The price per unit of the product sold.            9
                      This is the cost of one item, whether it's a
                      ticket, drink, or snack.

   total_value        The total amount spent in the transaction,         18
                      calculated as amount * price.
  
                                        
