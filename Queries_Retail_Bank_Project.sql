use Bank;

Select * from account_branches;
select * from accounts;
select * from branches;
select * from customers;
select * from transactions;

-- Get the first_name, last_name, city, state of all customers who live in “Chennai”.
Select first_name, last_name, city, state 
from customers 
where city = "Chennai";

-- List all accounts that are currently ‘Active’, ordered by open_date (latest first).
select * from accounts where status = "Active" order by open_date desc;

-- Show the top 20 transactions with the highest amount, with columns: transaction_id, account_id, txn_date, amount.
Select transaction_id, account_id, txn_date, amount from transactions order by amount desc limit 20;

-- Get all transactions where channel = 'ATM' and amount > 10,000.
select * from transactions where channel = "ATM" and amount >10000;

-- Find all customers who joined the bank in 2024 (based on join_date).
select * from customers where join_date between '2024-01-01' and '2024-12-31';
select * from customers where year(join_date) = 2024;

-- List all distinct cities where customers are located.
select distinct city from customers;

-- Find customers whose first name starts with ‘S’ and live in Tamil Nadu (state = 'TN').
Select first_name, state from customers where first_name like 'S%' and State = 'Tamil Nadu';

-- Get all transactions with txn_type IN ('Withdrawal', 'Payment') and amount between 5,000 and 50,000.
Select * from transactions where txn_type in ('Withdrawal', 'Payment') and amount between 5000 and 50000;

-- Find accounts that are not Active (i.e., status not equal to 'Active').
Select * from accounts where status != 'Active';

-- List customers whose segment is either ‘Premium’ or ‘VIP’.
Select * from customers where segment in ('Premium','VIP');

-- List all accounts with customer details: Columns: account_id, account_type, status, first_name, last_name, city.
Select account_id, account_type, status, first_name, last_name, city from customers join accounts on customers.customer_id= accounts.customer_id;

-- Show all transactions along with customer name (first_name, last_name) who made the transaction.
Select c.first_name, c.last_name, t.transaction_id, t.txn_type, t.txn_date, t.amount  from transactions t 
join accounts a on t.account_id = a.account_id join customers c on a.customer_id = c.customer_id;

-- List all customers and their accounts, including customers who do not have any account yet.
Select * from accounts , customers join accounts a on c.customer_id = a.customer_id;

-- Show each account and the branch_name of the branch it belongs to (using account_branches and branches).
Select a.account_id, a.account_type, b.branch_name from accounts a 
join account_branches ab on a.account_id = ab.account_id join branches b on ab.branch_id = b.branch_id;

-- List all branches and the number of accounts mapped to each branch, including branches with zero accounts.
Select b.branch_id, b.branch_name, count(ab.account_id) as Total_accounts from branches b 
left join account_branches ab on b.branch_id = ab.branch_id group by b.branch_id, b.branch_name order by Total_accounts desc; 

-- Count how many customers there are in each city.
Select city, count(*) as Total_customers from customers group by city; 

-- For each account_type, calculate: number of accounts average amount per transaction (based on transactions).
Select a.account_type, count(*) as total_accounts, avg(t.amount) as avg_txn_amount from accounts a 
left join transactions t on t.account_id = a.account_id group by a.account_type;

-- For each txn_type, get the total number of transactions and total amount
Select txn_type as Transaction_type, count(*) as total_transactions, sum(amount) as total_amount from transactions group by Transaction_type;

-- Find cities that have more than 500 customers (use HAVING).
Select city, count(*) as Total_customers from customers group by city having Total_customers>=500;

-- For each customer, calculate the total transaction amount (sum of amount over all their accounts). Show only customers whose total is greater than 2,00,000.
Select c.first_name, c.last_name, c.customer_id, sum(t.amount) as Total_amount from customers C 
join accounts a on c.customer_id = a.customer_id 
join transactions t on a.account_id = t.account_id 
group by c.first_name, c.last_name, c.customer_id having sum(t.amount) >200000;

-- Write a query to find customers whose total transaction amount is above the overall average transaction amount (customer level vs global average).
Select c.first_name, c.last_name, c.customer_id, sum(t.amount) as Total_amount from customers C 
join accounts a on c.customer_id = a.customer_id 
join transactions t on a.account_id = t.account_id 
group by c.first_name, c.last_name, c.customer_id having sum(t.amount) > (select avg(total_per_customer) from 
(Select c2.customer_id,sum(t2.amount) as total_per_customer from customers c2
join accounts a2 on c2.customer_id = a2.customer_id join transactions t2 ON a2.account_id = t2.account_id group by c2.customer_id) as derived); 

-- Find all accounts whose total transaction amount is greater than the average total transaction amount of all accounts.
Select a.account_id, a.account_type, sum(t.amount) as Total_amount from accounts a join transactions t on a.account_id = t.account_id group by a.account_id, a.account_type 
having sum(t.amount) > (select avg(total_per_account) from (select account_id, sum(amount) as total_per_account from transactions group by account_id) as x);

-- For each customer, rank their transaction amounts from highest to lowest.
Select a.customer_id, t.amount, rank() over (partition by t.account_id order by t.amount desc) as Amount_rank from transactions t join accounts a on a.account_id = t.account_id;

-- Find the top 3 highest-value transactions for each account.	
Select * from (select t.*, row_number() over (partition by t.account_id order by t.amount desc) as Rownumber from transactions t ) x where Rownumber <=3;

-- Find the difference between each transaction amount and the previous transaction (per account).
Select account_id, amount, txn_date, lag(amount) over (partition by account_id order by txn_date) as previous_amount from transactions;

-- Categorize transactions as 'High', 'Medium', 'Low' based on amount.
Select transaction_id, amount, CASE 
when amount >75000 then 'HIGH' 
when amount >25000 then'Medium' 
else 'Low' 
end as amount_category from transactions;

-- Label customers as 'Old Customer' or 'New Customer' based on join year.
Select first_name, last_name, join_date, CASE when year(join_date) >=2023 then 'New customer' else 'Old customer' end as customer_type from customers;

-- Count how many customers joined each year.
Select year(join_date) as join_year, count(*) from customers group by year(join_date) order by join_year;

-- Show monthly transaction totals (YYYY-MM format).
Select date_format(txn_date, '%Y-%M') as monthyear, sum(amount) from transactions group by date_format(txn_date, '%Y-%M');

-- Standardize channel values: if there are variations like 'atm', 'ATM ', 'Atm', write a query that groups them together case-insensitively and shows total amount per normalized channel.
Select UPPER(TRIM(channel)) as normalized_channel, count(*) as total_transactions, sum(amount) as total_amount from transactions group by UPPER(TRIM(channel));

-- For each customer, find their largest single transaction amount using RANK() or ROW_NUMBER().
Select customer_id, first_name, last_name,transaction_id, amount as largest_transaction from 
(select c.customer_id, c.first_name, c.last_name,t.transaction_id, t.amount, 
row_number() over (partition by c.customer_id order by t.amount desc) as row_num 
from customers c join accounts a on a.customer_id = c.customer_id 
join transactions t on t.account_id = a.account_id) as x;


-- Top 3 transactions per customer
Select c.customer_id, c.first_name, c.last_name, t.transaction_id, t.amount from customers 
join accounts on c.customer_id = a.customer_id 
join transactions t on a.account_id = t.account_id
