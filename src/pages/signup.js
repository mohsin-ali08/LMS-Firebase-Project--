import { useNavigate, Link } from "react-router-dom";
import { useState } from "react";
import { supabase } from "../config/supabaseClient";
import { Form, Input, Button, Typography, message, Divider, Card } from "antd";
import { MailOutlined, LockOutlined, UserOutlined } from "@ant-design/icons";
import signupImage from "../assets/Homepage.jpeg";

const { Title, Text } = Typography;

export default function Signup() {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);

  const handleSignup = async (values) => {
    const { name, email, password } = values;
    setLoading(true);

    try {
      const { data, error } = await supabase.auth.signUp({
        email,
        password,
        options: {
          data: { name, type: "student" },
        },
      });

      if (error) {
        message.error(error.message);
        return;
      }

      if (!data.session) {
        message.success("Account created! Please confirm your email, then login.");
        navigate("/");
        return;
      }

      message.success("Account created successfully!");
      navigate("/student-dashboard");
    } catch (error) {
      console.error("Error during signup:", error);
      message.error("Signup failed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="flex items-center justify-center min-h-screen bg-gray-200">
      <div className="flex flex-col lg:flex-row w-full max-w-7xl bg-white shadow-lg overflow-hidden">
        {/* Form Section */}
        <div className="w-full lg:w-1/2 flex items-center justify-center bg-gray-200">
          <div className="w-full max-w-lg">
            <Card className="shadow-lg rounded-xl bg-white" style={{ borderRadius: "12px" }}>
              <Title level={2} className="text-center text-gray-800 text-xl md:text-2xl">
                Create Account
              </Title>
              <Divider />
              <Text type="none" className="block text-center text-gray-700 text-sm md:text-base">
                Sign up to start your learning journey. Access courses and track your results.
              </Text>

              <Form className="py-4 bg-gray-100 px-2 rounded-lg" layout="vertical" onFinish={handleSignup}>
                <Form.Item label="Full Name" name="name" rules={[{ required: true, message: "Please enter your name!" }]}>
                  <Input prefix={<UserOutlined className="text-gray-400" />} placeholder="Enter your name" className="rounded-lg py-2" />
                </Form.Item>

                <Form.Item label="Email" name="email" rules={[{ required: true, type: "email", message: "Please enter a valid email!" }]}>
                  <Input prefix={<MailOutlined className="text-gray-400" />} placeholder="Enter your email" className="rounded-lg py-2" />
                </Form.Item>

                <Form.Item label="Password" name="password" rules={[{ required: true, min: 6, message: "Password must be at least 6 characters!" }]}>
                  <Input.Password prefix={<LockOutlined className="text-gray-400" />} placeholder="Enter your password" className="rounded-lg py-2" />
                </Form.Item>

                <Form.Item>
                  <Button
                    type="none"
                    className="bg-blue-700 py-5 text-white font-semibold hover:bg-blue-600 rounded-lg"
                    htmlType="submit"
                    loading={loading}
                    block
                  >
                    Sign Up
                  </Button>
                </Form.Item>

                <div className="text-center">
                  <Text type="secondary" className="text-sm">
                    Already have an account?{" "}
                    <Link to="/" className="text-blue-700 font-semibold">
                      Login
                    </Link>
                  </Text>
                </div>
              </Form>
            </Card>
          </div>
        </div>

        {/* Image Section */}
        <div className="w-full lg:w-1/2 relative hidden lg:block">
          <div className="absolute bottom-0 left-0 w-full h-full bg-black bg-opacity-40 flex items-end justify-center z-10 p-6">
            <div className="text-center text-white pb-[50px]">
              <h2 className="text-2xl font-bold mb-2 md:text-2xl">Join Our Learning Platform</h2>
              <p className="text-sm md:text-lg">
                Create your account to access personalized dashboards, courses, and track your academic progress with ease.
              </p>
            </div>
          </div>
          <img src={signupImage} alt="Learning Management System" className="w-full h-full object-cover" />
        </div>
      </div>
    </div>
  );
}
