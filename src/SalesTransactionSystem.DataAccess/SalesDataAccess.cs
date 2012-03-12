using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace SalesTransactionSystem.DataAccess
{
    /// <summary>
    /// Data Access Layer for Sales Transaction System
    /// Handles all database operations using ADO.NET
    /// </summary>
    public class SalesDataAccess
    {
        private readonly string _connectionString;

        public SalesDataAccess()
        {
            _connectionString = ConfigurationManager.ConnectionStrings["SalesTransactionDB"].ConnectionString;
        }

        #region Transaction Management

        /// <summary>
        /// Creates a new sales transaction
        /// </summary>
        public int CreateSalesTransaction(int branchId, int customerId, int salesRepId, 
            DateTime transactionDate, string paymentMethod, string notes, string createdBy, 
            out string transactionNumber)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_CreateSalesTransaction", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    // Input parameters
                    cmd.Parameters.AddWithValue("@BranchID", branchId);
                    cmd.Parameters.AddWithValue("@CustomerID", customerId);
                    cmd.Parameters.AddWithValue("@SalesRepID", salesRepId);
                    cmd.Parameters.AddWithValue("@TransactionDate", transactionDate);
                    cmd.Parameters.AddWithValue("@PaymentMethod", paymentMethod);
                    cmd.Parameters.AddWithValue("@Notes", notes ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@CreatedBy", createdBy);

                    // Output parameters
                    SqlParameter transactionIdParam = new SqlParameter("@TransactionID", SqlDbType.Int)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(transactionIdParam);

                    SqlParameter transactionNumberParam = new SqlParameter("@TransactionNumber", SqlDbType.VarChar, 30)
                    {
                        Direction = ParameterDirection.Output
                    };
                    cmd.Parameters.Add(transactionNumberParam);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    transactionNumber = transactionNumberParam.Value.ToString();
                    return Convert.ToInt32(transactionIdParam.Value);
                }
            }
        }

        /// <summary>
        /// Adds a detail line to a transaction
        /// </summary>
        public void AddTransactionDetail(int transactionId, int productId, int quantity, 
            decimal unitPrice, decimal discountPercent)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_AddTransactionDetail", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@TransactionID", transactionId);
                    cmd.Parameters.AddWithValue("@ProductID", productId);
                    cmd.Parameters.AddWithValue("@Quantity", quantity);
                    cmd.Parameters.AddWithValue("@UnitPrice", unitPrice);
                    cmd.Parameters.AddWithValue("@DiscountPercent", discountPercent);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
        }

        /// <summary>
        /// Gets transaction details by ID
        /// </summary>
        public DataSet GetSalesTransaction(int transactionId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_GetSalesTransaction", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@TransactionID", transactionId);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataSet ds = new DataSet();
                    adapter.Fill(ds);
                    return ds;
                }
            }
        }

        /// <summary>
        /// Gets daily sales summary
        /// </summary>
        public DataTable GetDailySalesSummary(DateTime startDate, DateTime endDate, int? branchId = null)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_GetDailySalesSummary", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@StartDate", startDate);
                    cmd.Parameters.AddWithValue("@EndDate", endDate);
                    cmd.Parameters.AddWithValue("@BranchID", branchId ?? (object)DBNull.Value);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    return dt;
                }
            }
        }

        /// <summary>
        /// Gets top selling products
        /// </summary>
        public DataTable GetTopSellingProducts(DateTime startDate, DateTime endDate, int topN = 10)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_GetTopSellingProducts", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@StartDate", startDate);
                    cmd.Parameters.AddWithValue("@EndDate", endDate);
                    cmd.Parameters.AddWithValue("@TopN", topN);

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    adapter.Fill(dt);
                    return dt;
                }
            }
        }

        /// <summary>
        /// Records a payment
        /// </summary>
        public void RecordPayment(int transactionId, DateTime paymentDate, string paymentMethod, 
            decimal amount, string referenceNumber, string notes, string createdBy)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                using (SqlCommand cmd = new SqlCommand("dbo.usp_RecordPayment", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@TransactionID", transactionId);
                    cmd.Parameters.AddWithValue("@PaymentDate", paymentDate);
                    cmd.Parameters.AddWithValue("@PaymentMethod", paymentMethod);
                    cmd.Parameters.AddWithValue("@Amount", amount);
                    cmd.Parameters.AddWithValue("@ReferenceNumber", referenceNumber ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@Notes", notes ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@CreatedBy", createdBy);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
            }
        }

        #endregion

        #region Master Data

        /// <summary>
        /// Gets all active branches
        /// </summary>
        public DataTable GetBranches()
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                string query = "SELECT BranchID, BranchCode, BranchName, City, State FROM dbo.Branches WHERE IsActive = 1 ORDER BY BranchName";
                SqlDataAdapter adapter = new SqlDataAdapter(query, conn);
                DataTable dt = new DataTable();
                adapter.Fill(dt);
                return dt;
            }
        }

        /// <summary>
        /// Gets all active customers
        /// </summary>
        public DataTable GetCustomers()
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                string query = @"SELECT CustomerID, CustomerCode, 
                                FirstName + ' ' + LastName AS CustomerName, 
                                CompanyName, Email, Phone, CustomerType 
                                FROM dbo.Customers 
                                WHERE IsActive = 1 
                                ORDER BY FirstName, LastName";
                SqlDataAdapter adapter = new SqlDataAdapter(query, conn);
                DataTable dt = new DataTable();
                adapter.Fill(dt);
                return dt;
            }
        }

        /// <summary>
        /// Gets all active products
        /// </summary>
        public DataTable GetProducts()
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                string query = @"SELECT p.ProductID, p.ProductCode, p.ProductName, 
                                p.UnitPrice, p.StockQuantity, pc.CategoryName
                                FROM dbo.Products p
                                INNER JOIN dbo.ProductCategories pc ON p.CategoryID = pc.CategoryID
                                WHERE p.IsActive = 1
                                ORDER BY p.ProductName";
                SqlDataAdapter adapter = new SqlDataAdapter(query, conn);
                DataTable dt = new DataTable();
                adapter.Fill(dt);
                return dt;
            }
        }

        /// <summary>
        /// Gets all active sales representatives
        /// </summary>
        public DataTable GetSalesRepresentatives()
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            {
                string query = @"SELECT SalesRepID, EmployeeCode, 
                                FirstName + ' ' + LastName AS SalesRepName, 
                                Email, Phone
                                FROM dbo.SalesRepresentatives
                                WHERE IsActive = 1
                                ORDER BY FirstName, LastName";
                SqlDataAdapter adapter = new SqlDataAdapter(query, conn);
                DataTable dt = new DataTable();
                adapter.Fill(dt);
                return dt;
            }
        }

        #endregion
    }
}
